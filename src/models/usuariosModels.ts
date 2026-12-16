import { prisma } from '../config/prisma.js';
import type { Prisma } from '../generated/prisma/client.js';

// nunca se devuelve el password_hash
const PUBLICO = { id: true, email: true, rol: true, id_empleado: true };

class UsuariosModel {
  static obtenerPorEmail(email: string) {
    return prisma.usuario.findUnique({ where: { email }, include: { empleado: { select: { activo: true } } } });
  }

  static obtenerPorId(id: number) {
    return prisma.usuario.findUnique({ where: { id }, select: PUBLICO });
  }

  static crear(datos: Prisma.UsuarioUncheckedCreateInput) {
    return prisma.usuario.create({ data: datos, select: PUBLICO });
  }
}

export default UsuariosModel;
