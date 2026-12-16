import type { Schema } from 'express-validator';

// para el PATCH: los mismos campos del esquema, pero opcionales
export const camposOpcionales = (schema: Schema): Schema => {
  const entradas = Object.entries(schema).map(([campo, reglas]) => {
    // si el campo ya tenía su propio optional (ej. aceptar null) se respeta
    return [campo, { optional: true, ...reglas }];
  });

  return Object.fromEntries(entradas);
};
