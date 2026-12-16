import type { Schema } from 'express-validator';
import { camposOpcionales } from './camposOpcionales.js';
import { reglaFecha } from './fechas.js';

export const ALICUOTAS_IVA = [0, 10.5, 21, 27];

export const productoValidationSchema: Schema = {
  nombre: {
    notEmpty: { errorMessage: 'El campo nombre no puede estar vacío' },
    isString: { errorMessage: 'El campo nombre debe ser texto' },
    isLength: {
      options: { max: 100 },
      errorMessage: 'El campo nombre puede tener hasta 100 caracteres'
    },
    trim: true
  },
  descripcion: {
    optional: true,
    isString: { errorMessage: 'El campo descripción debe ser texto' },
    trim: true
  },
  precio: {
    notEmpty: { errorMessage: 'El campo precio no puede estar vacío' },
    isFloat: {
      options: { gt: 0 },
      errorMessage: 'El campo precio debe ser un número mayor a 0'
    }
  },
  stock: {
    optional: true,
    isInt: {
      options: { min: 0 },
      errorMessage: 'El campo stock debe ser un entero mayor o igual a 0'
    },
    toInt: true
  },
  // el precio es neto; la alícuota decide cuánto IVA se suma en el pedido
  alicuota_iva: {
    optional: true,
    isIn: { options: [ALICUOTAS_IVA.map(String)], errorMessage: 'La alícuota de IVA debe ser 0, 10.5, 21 o 27' },
    toFloat: true
  },
  // null = producto no perecedero
  fecha_vencimiento: {
    optional: { options: { values: 'null' } },
    ...reglaFecha('fecha de vencimiento')
  },
  id_categoria: {
    notEmpty: { errorMessage: 'El campo id de la categoría no puede estar vacío' },
    isInt: {
      options: { min: 1 },
      errorMessage: 'El campo id de la categoría debe ser un entero positivo'
    },
    toInt: true
  },
  id_proveedor: {
    notEmpty: { errorMessage: 'El campo id del proveedor no puede estar vacío' },
    isInt: {
      options: { min: 1 },
      errorMessage: 'El campo id del proveedor debe ser un entero positivo'
    },
    toInt: true
  }
};

export const productoPatchValidationSchema: Schema = camposOpcionales(productoValidationSchema);
