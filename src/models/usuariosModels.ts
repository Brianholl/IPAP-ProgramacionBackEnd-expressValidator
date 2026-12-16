import { prisma } from '../config/prisma.js';
import type { Prisma } from '../generated/prisma/client.js';

// nunca se devuelve el password_hash
const PUBLICO = { id: true, email: true, rol: true };

class UsuariosModel {
  static obtenerPorEmail(email: string) {
    return prisma.usuario.findUnique({ where: { email } });
  }

  static obtenerPorId(id: number) {
    return prisma.usuario.findUnique({ where: { id }, select: PUBLICO });
  }

  static crear(datos: Prisma.UsuarioCreateInput) {
    return prisma.usuario.create({ data: datos, select: PUBLICO });
  }
}

export default UsuariosModel;
