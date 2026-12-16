import { prisma } from '../config/prisma.js';

// ?provincia= acepta el id o parte del nombre (igual que ?categoria= en productos)
export const filtroProvincia = (valor: string) =>
  isNaN(Number(valor)) ? { nombre: { contains: valor } } : { id: Number(valor) };

class ProvinciasModel {
  static obtenerTodas() {
    return prisma.provincia.findMany({ orderBy: { nombre: 'asc' } });
  }
}

export default ProvinciasModel;
