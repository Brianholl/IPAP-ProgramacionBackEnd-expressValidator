import { prisma } from '../config/prisma.js';
import type { Prisma } from '../generated/prisma/client.js';
import { filtroProvincia } from './provinciasModels.js';

const conProvincia = { provincia: { select: { nombre: true } } };

class ProveedoresModel {
  static obtenerTodos(filtros: { nombre?: string | undefined; provincia?: string | undefined; incluirInactivos: boolean }) {
    const where: Prisma.ProveedorWhereInput = {};
    if (!filtros.incluirInactivos) where.activo = true;
    if (filtros.nombre) where.nombre_empresa = { contains: filtros.nombre };
    if (filtros.provincia) where.provincia = filtroProvincia(filtros.provincia);
    return prisma.proveedor.findMany({ where, include: conProvincia, orderBy: { id: 'asc' } });
  }

  static obtenerPorId(id: number) {
    return prisma.proveedor.findUnique({ where: { id }, include: conProvincia });
  }

  static obtenerConProductos(id: number) {
    return prisma.proveedor.findUnique({
      where: { id },
      include: {
        productos: {
          orderBy: { nombre: 'asc' },
          include: { categoria: { select: { nombre: true } } }
        }
      }
    });
  }

  static async obtenerEstadisticas() {
    const proveedores = await prisma.proveedor.findMany({
      select: { id: true, nombre_empresa: true, _count: { select: { productos: true } } }
    });
    const precios = await prisma.producto.groupBy({ by: ['id_proveedor'], _avg: { precio: true } });

    return proveedores
      .map((p) => ({
        id: p.id,
        nombre_empresa: p.nombre_empresa,
        total_productos: p._count.productos,
        precio_promedio: precios.find((x) => x.id_proveedor === p.id)?._avg.precio?.toDecimalPlaces(2) ?? 0
      }))
      .sort((a, b) => b.total_productos - a.total_productos);
  }

  static crear(datos: Prisma.ProveedorUncheckedCreateInput) {
    return prisma.proveedor.create({ data: datos });
  }

  static actualizar(id: number, datos: Prisma.ProveedorUncheckedUpdateInput) {
    return prisma.proveedor.update({ where: { id }, data: datos });
  }

  static eliminar(id: number) {
    return prisma.proveedor.delete({ where: { id } });
  }
}

export default ProveedoresModel;
