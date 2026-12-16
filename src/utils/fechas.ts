import { ErrorHttp } from '../middleware/errores.js';

// hoy a las 00:00, con el día de la hora local (las columnas DATE se guardan sin hora)
export const hoy = () => {
  const ahora = new Date();
  return new Date(Date.UTC(ahora.getFullYear(), ahora.getMonth(), ahora.getDate()));
};

export const sumarDias = (fecha: Date, dias: number) => new Date(fecha.getTime() + dias * 24 * 60 * 60 * 1000);

// años cumplidos entre dos fechas (sirve para la edad y para la antigüedad)
export const aniosEntre = (desde: Date, hasta: Date) => {
  let anios = hasta.getUTCFullYear() - desde.getUTCFullYear();
  const cumplio =
    hasta.getUTCMonth() > desde.getUTCMonth() ||
    (hasta.getUTCMonth() === desde.getUTCMonth() && hasta.getUTCDate() >= desde.getUTCDate());
  return cumplio ? anios : anios - 1;
};

// "AAAA-MM-DD" -> Date (prisma necesita un Date para las columnas DATE)
export const aFecha = (valor: unknown, campo: string) => {
  const fecha = new Date(String(valor));
  if (isNaN(fecha.getTime())) throw new ErrorHttp(400, `${campo} no es una fecha válida (AAAA-MM-DD)`);
  return fecha;
};

// convierte a Date los campos de fecha que hayan venido en el body
export const convertirFechas = (datos: any, campos: string[]) => {
  for (const campo of campos) {
    if (datos[campo] !== undefined && datos[campo] !== null) datos[campo] = aFecha(datos[campo], campo);
  }
  return datos;
};

// para express-validator: fecha real con formato AAAA-MM-DD (strict rechaza 2026-02-30)
export const reglaFecha = (nombre: string) => ({
  matches: { options: /^\d{4}-\d{2}-\d{2}$/, errorMessage: `El campo ${nombre} debe tener formato AAAA-MM-DD`, bail: true },
  isISO8601: { options: { strict: true }, errorMessage: `El campo ${nombre} no es una fecha válida` }
});
