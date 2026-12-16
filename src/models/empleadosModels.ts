import { prisma } from '../config/prisma.js';
import type { Prisma } from '../generated/prisma/client.js';
import { hoy, aniosEntre } from '../utils/fechas.js';

interface FilaCategoria {
  categoria: string;
  unidades: number;
  facturado_neto: string;
}

class EmpleadosModel {
  static obtenerTodos(filtros: { cargo?: string | undefined; incluirInactivos: boolean }) {
    const where: Prisma.EmpleadoWhereInput = {};
    if (!filtros.incluirInactivos) where.activo = true;
    if (filtros.cargo) where.cargo = { contains: filtros.cargo };
    return prisma.empleado.findMany({ where, orderBy: { id: 'asc' } });
  }

  // historial en la distribuidora: pedidos que gestionó y qué vendió de cada categoría
  static async obtenerHistorial(id: number) {
    const empleado = await prisma.empleado.findUnique({ where: { id } });
    if (!empleado) return null;

    const [pedidos, porEstado, vigentes, porCategoria] = await Promise.all([
      prisma.pedido.findMany({
        where: { id_empleado: id },
        orderBy: { fecha: 'desc' },
        select: { id: true, numero_factura: true, fecha: true, estado: true, total: true, cliente: { select: { nombre: true } } }
      }),
      prisma.pedido.groupBy({ by: ['estado'], where: { id_empleado: id }, _count: { id: true } }),
      // lo facturado no cuenta los pedidos cancelados
      prisma.pedido.aggregate({
        where: { id_empleado: id, estado: { not: 'Cancelado' } },
        _sum: { subtotal_neto: true, iva: true }
      }),
      prisma.$queryRaw<FilaCategoria[]>`
        SELECT c.nombre AS categoria, SUM(pd.cantidad) AS unidades, SUM(pd.subtotal) AS facturado_neto
        FROM pedidos_detalle pd
        JOIN pedidos pe   ON pe.id = pd.id_pedido
        JOIN productos pr ON pr.id = pd.id_producto
        JOIN categorias c ON c.id = pr.id_categoria
        WHERE pe.id_empleado = ${id} AND pe.estado <> 'Cancelado'
        GROUP BY c.id, c.nombre
        ORDER BY facturado_neto DESC`
    ]);

    return {
      empleado: {
        id: empleado.id,
        nombre: `${empleado.nombre} ${empleado.apellido}`,
        cargo: empleado.cargo,
        activo: empleado.activo,
        fecha_ingreso: empleado.fecha_ingreso,
        antiguedad_anios: aniosEntre(empleado.fecha_ingreso, hoy()),
        edad: aniosEntre(empleado.fecha_nacimiento, hoy())
      },
      resumen: {
        pedidos: pedidos.length,
        facturado_neto: Number(vigentes._sum.subtotal_neto ?? 0),
        iva: Number(vigentes._sum.iva ?? 0)
      },
      por_estado: porEstado.map((f) => ({ estado: f.estado, pedidos: f._count.id })),
      por_categoria: porCategoria.map((f) => ({ categoria: f.categoria, unidades: Number(f.unidades), facturado_neto: Number(f.facturado_neto) })),
      pedidos: pedidos.map((p) => ({ ...p, cliente: p.cliente.nombre }))
    };
  }

  static obtenerPorId(id: number) {
    return prisma.empleado.findUnique({ where: { id } });
  }

  // ventas de cada empleado
  static async obtenerEstadisticasVentas() {
    const ventas = await prisma.pedido.groupBy({
      by: ['id_empleado'],
      _count: { id: true },
      _sum: { total: true },
      _avg: { total: true }
    });
    const empleados = await prisma.empleado.findMany();

    return empleados
      .map((e) => {
        const v = ventas.find((x) => x.id_empleado === e.id);
        return {
          id: e.id,
          empleado: `${e.nombre} ${e.apellido}`,
          cargo: e.cargo,
          total_pedidos: v?._count.id ?? 0,
          total_facturado: Number(v?._sum.total ?? 0),
          promedio_por_pedido: Number(v?._avg.total?.toDecimalPlaces(2) ?? 0)
        };
      })
      .sort((a, b) => b.total_facturado - a.total_facturado);
  }

  static crear(datos: Prisma.EmpleadoCreateInput) {
    return prisma.empleado.create({ data: datos });
  }

  static actualizar(id: number, datos: Prisma.EmpleadoUpdateInput) {
    return prisma.empleado.update({ where: { id }, data: datos });
  }

  static eliminar(id: number) {
    return prisma.empleado.delete({ where: { id } });
  }
}

export default EmpleadosModel;
