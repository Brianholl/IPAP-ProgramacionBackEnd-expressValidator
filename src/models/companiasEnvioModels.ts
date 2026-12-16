import { prisma } from '../config/prisma.js';
import type { Prisma } from '../generated/prisma/client.js';
import { filtroProvincia } from './provinciasModels.js';

const conCobertura = {
  cobertura: { select: { provincia: { select: { id: true, nombre: true } } }, orderBy: { id_provincia: 'asc' as const } }
};

class CompaniasEnvioModel {
  static obtenerTodos(filtros: { provincia?: string | undefined; incluirInactivos: boolean }) {
    const where: Prisma.CompaniaEnvioWhereInput = {};
    if (!filtros.incluirInactivos) where.activo = true;
    // las que llegan a esa provincia
    if (filtros.provincia) where.cobertura = { some: { provincia: filtroProvincia(filtros.provincia) } };
    return prisma.companiaEnvio.findMany({ where, orderBy: { id: 'asc' } });
  }

  static obtenerPorId(id: number) {
    return prisma.companiaEnvio.findUnique({ where: { id }, include: conCobertura });
  }

  // reemplaza la cobertura entera: se borra la anterior y se carga la nueva, todo o nada
  static reemplazarCobertura(id: number, provincias: number[]) {
    return prisma.$transaction(async (tx) => {
      await tx.companiaProvincia.deleteMany({ where: { id_compania: id } });
      await tx.companiaProvincia.createMany({ data: provincias.map((id_provincia) => ({ id_compania: id, id_provincia })) });
      return tx.companiaEnvio.findUnique({ where: { id }, include: conCobertura });
    });
  }

  // cantidad de envíos y total transportado por compañía
  static async obtenerEstadisticas() {
    const envios = await prisma.pedido.groupBy({
      by: ['id_compania_envio'],
      _count: { id: true },
      _sum: { total: true }
    });
    const companias = await prisma.companiaEnvio.findMany();

    return companias
      .map((c) => {
        const e = envios.find((x) => x.id_compania_envio === c.id);
        return {
          id: c.id,
          nombre: c.nombre,
          total_envios: e?._count.id ?? 0,
          total_facturado_transportado: Number(e?._sum.total ?? 0)
        };
      })
      .sort((a, b) => b.total_envios - a.total_envios);
  }

  static crear(datos: Prisma.CompaniaEnvioCreateInput) {
    return prisma.companiaEnvio.create({ data: datos });
  }

  static actualizar(id: number, datos: Prisma.CompaniaEnvioUpdateInput) {
    return prisma.companiaEnvio.update({ where: { id }, data: datos });
  }

  static eliminar(id: number) {
    return prisma.companiaEnvio.delete({ where: { id } });
  }
}

export default CompaniasEnvioModel;
