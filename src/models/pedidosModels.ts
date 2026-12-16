import { prisma } from '../config/prisma.js';
import { ErrorHttp } from '../middleware/errores.js';
import { Prisma, type EstadoPedido } from '../generated/prisma/client.js';
import { hoy } from '../utils/fechas.js';

export interface NuevoPedido {
  numero_factura: string;
  id_cliente: number;
  id_empleado: number;
  id_compania_envio: number;
  estado?: EstadoPedido | undefined;
  items: { id_producto: number; cantidad: number }[];
}

const cabecera = {
  cliente: { select: { nombre: true, cuit_dni: true, direccion: true, localidad: true, codigo_postal: true, provincia: { select: { nombre: true } } } },
  empleado: { select: { nombre: true, apellido: true } },
  compania_envio: { select: { nombre: true } }
} satisfies Prisma.PedidoInclude; // satisfies: TS avisa si un campo no existe

const fechaTexto = (fecha: Date) => fecha.toISOString().slice(0, 10);

// la compañía tiene que existir, estar activa y llegar a la provincia del cliente
const validarCompania = async (db: Prisma.TransactionClient, idCompania: number, idProvincia: number) => {
  const compania = await db.companiaEnvio.findUnique({
    where: { id: idCompania },
    include: { cobertura: { where: { id_provincia: idProvincia } } }
  });
  if (!compania) throw new ErrorHttp(400, `La compañía de envío ${idCompania} no existe.`);
  if (!compania.activo) throw new ErrorHttp(400, `La compañía "${compania.nombre}" está inactiva.`);
  if (compania.cobertura.length === 0) throw new ErrorHttp(400, `La compañía "${compania.nombre}" no llega a la provincia del cliente.`);
};

class PedidosModel {
  static obtenerTodos(filtros: { estado?: EstadoPedido | undefined; clienteId?: number | undefined; empleadoId?: number | undefined }) {
    const where: Prisma.PedidoWhereInput = {};
    if (filtros.estado) where.estado = filtros.estado;
    if (filtros.clienteId) where.id_cliente = filtros.clienteId;
    if (filtros.empleadoId) where.id_empleado = filtros.empleadoId;

    return prisma.pedido.findMany({
      where,
      include: cabecera,
      orderBy: { fecha: 'desc' }
    });
  }

  static obtenerPorId(id: number) {
    return prisma.pedido.findUnique({
      where: { id },
      include: {
        ...cabecera,
        detalles: { include: { producto: { select: { nombre: true } } } }
      }
    });
  }

  static async obtenerEstadisticas() {
    const filas = await prisma.pedido.groupBy({
      by: ['estado'],
      _count: { id: true },
      _sum: { total: true },
      _avg: { total: true }
    });
    return filas.map((f) => ({
      estado: f.estado,
      cantidad_pedidos: f._count.id,
      total_facturado: f._sum.total ?? 0,
      promedio_venta: f._avg.total?.toDecimalPlaces(2) ?? 0
    }));
  }

  // transaccion: si algo falla no se guarda nada
  static crear(pedido: NuevoPedido) {
    return prisma.$transaction(async (tx) => {
      // estado de visibilidad: no se usan registros inactivos en pedidos nuevos
      const cliente = await tx.cliente.findUnique({ where: { id: pedido.id_cliente } });
      if (!cliente) throw new ErrorHttp(400, `El cliente ${pedido.id_cliente} no existe.`);
      if (!cliente.activo) throw new ErrorHttp(400, `El cliente "${cliente.nombre}" está inactivo.`);

      const empleado = await tx.empleado.findUnique({ where: { id: pedido.id_empleado } });
      if (!empleado) throw new ErrorHttp(400, `El empleado ${pedido.id_empleado} no existe.`);
      if (!empleado.activo) throw new ErrorHttp(400, `El empleado ${empleado.nombre} ${empleado.apellido} está inactivo.`);

      await validarCompania(tx, pedido.id_compania_envio, cliente.id_provincia);

      // si un producto viene repetido sumo las cantidades
      const cantidades = new Map<number, number>();
      for (const item of pedido.items) {
        cantidades.set(item.id_producto, (cantidades.get(item.id_producto) ?? 0) + item.cantidad);
      }

      const renglones: Prisma.PedidoDetalleUncheckedCreateWithoutPedidoInput[] = [];
      // Decimal y no number: con plata no se usa coma flotante
      let neto = new Prisma.Decimal(0);
      let iva = new Prisma.Decimal(0);

      for (const [id_producto, cantidad] of cantidades) {
        const producto = await tx.producto.findUnique({ where: { id: id_producto } });
        if (!producto) throw new ErrorHttp(400, `El producto ${id_producto} no existe.`);
        if (!producto.activo) throw new ErrorHttp(400, `El producto "${producto.nombre}" está inactivo.`);
        // vence hoy todavía se puede vender; vencido (antes de hoy) no
        if (producto.fecha_vencimiento && producto.fecha_vencimiento < hoy()) {
          throw new ErrorHttp(400, `"${producto.nombre}" está vencido (venció el ${fechaTexto(producto.fecha_vencimiento)}).`);
        }
        if (producto.stock < cantidad) {
          throw new ErrorHttp(400, `Stock insuficiente de "${producto.nombre}" (hay ${producto.stock}).`);
        }

        // el precio es neto; se guarda la alícuota del momento, como el precio_unitario
        const subtotal = producto.precio.mul(cantidad);
        const ivaRenglon = subtotal.mul(producto.alicuota_iva).div(100).toDecimalPlaces(2);
        neto = neto.add(subtotal);
        iva = iva.add(ivaRenglon);
        renglones.push({
          id_producto,
          cantidad,
          precio_unitario: producto.precio,
          subtotal,
          alicuota_iva: producto.alicuota_iva,
          iva: ivaRenglon
        });

        await tx.producto.update({ where: { id: id_producto }, data: { stock: { decrement: cantidad } } });
      }

      return tx.pedido.create({
        data: {
          numero_factura: pedido.numero_factura,
          ...(pedido.estado && { estado: pedido.estado }),
          subtotal_neto: neto,
          iva,
          total: neto.add(iva),
          id_cliente: pedido.id_cliente,
          id_empleado: pedido.id_empleado,
          id_compania_envio: pedido.id_compania_envio,
          detalles: { create: renglones }
        },
        include: { ...cabecera, detalles: true }
      });
    });
  }

  static async actualizar(id: number, datos: { estado?: EstadoPedido | undefined; id_compania_envio?: number | undefined }) {
    if (datos.id_compania_envio) {
      const pedido = await prisma.pedido.findUnique({ where: { id }, select: { cliente: { select: { id_provincia: true } } } });
      if (!pedido) throw new ErrorHttp(404, 'Pedido no encontrado');
      await validarCompania(prisma, datos.id_compania_envio, pedido.cliente.id_provincia);
    }
    const data: Prisma.PedidoUncheckedUpdateInput = {};
    if (datos.estado) data.estado = datos.estado;
    if (datos.id_compania_envio) data.id_compania_envio = datos.id_compania_envio;
    return prisma.pedido.update({ where: { id }, data, include: cabecera });
  }

  // el detalle se borra solo (cascade)
  static eliminar(id: number) {
    return prisma.pedido.delete({ where: { id } });
  }
}

export default PedidosModel;
