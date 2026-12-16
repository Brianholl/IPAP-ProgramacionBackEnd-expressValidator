import type { Schema } from 'express-validator';
import { camposOpcionales } from './camposOpcionales.js';
import { reglaFecha, aniosEntre, hoy } from './fechas.js';

export const empleadoValidationSchema: Schema = {
  nombre: {
    notEmpty: { errorMessage: 'El campo nombre no puede estar vacío' },
    isString: { errorMessage: 'El campo nombre debe ser texto' },
    isLength: {
      options: { max: 50 },
      errorMessage: 'El campo nombre puede tener hasta 50 caracteres'
    },
    trim: true
  },
  apellido: {
    notEmpty: { errorMessage: 'El campo apellido no puede estar vacío' },
    isString: { errorMessage: 'El campo apellido debe ser texto' },
    isLength: {
      options: { max: 50 },
      errorMessage: 'El campo apellido puede tener hasta 50 caracteres'
    },
    trim: true
  },
  dni: {
    notEmpty: { errorMessage: 'El campo DNI no puede estar vacío' },
    isString: { errorMessage: 'El campo DNI debe ser texto' },
    isLength: {
      options: { max: 20 },
      errorMessage: 'El campo DNI puede tener hasta 20 caracteres'
    },
    trim: true
  },
  cargo: {
    notEmpty: { errorMessage: 'El campo cargo no puede estar vacío' },
    isString: { errorMessage: 'El campo cargo debe ser texto' },
    isLength: {
      options: { max: 50 },
      errorMessage: 'El campo cargo puede tener hasta 50 caracteres'
    },
    trim: true
  },
  email: {
    notEmpty: { errorMessage: 'El campo email no puede estar vacío' },
    isEmail: { errorMessage: 'El formato del email no es válido' },
    isLength: {
      options: { max: 100 },
      errorMessage: 'El campo email puede tener hasta 100 caracteres'
    }
  },
  telefono: {
    notEmpty: { errorMessage: 'El campo teléfono no puede estar vacío' },
    isString: { errorMessage: 'El campo teléfono debe ser texto' },
    isLength: {
      options: { max: 30 },
      errorMessage: 'El campo teléfono puede tener hasta 30 caracteres'
    },
    trim: true
  },
  fecha_ingreso: {
    notEmpty: { errorMessage: 'El campo fecha de ingreso no puede estar vacío' },
    ...reglaFecha('fecha de ingreso')
  },
  fecha_nacimiento: {
    notEmpty: { errorMessage: 'El campo fecha de nacimiento no puede estar vacío' },
    ...reglaFecha('fecha de nacimiento'),
    custom: {
      options: (valor: string, { req }) => {
        const nacimiento = new Date(valor);
        if (isNaN(nacimiento.getTime())) return true; // el formato ya lo marca reglaFecha
        if (aniosEntre(nacimiento, hoy()) < 18) throw new Error('El empleado tiene que ser mayor de 18 años');
        // si en el mismo body viene la fecha de ingreso, tiene que ser posterior
        if (req.body.fecha_ingreso && valor >= req.body.fecha_ingreso) {
          throw new Error('La fecha de nacimiento tiene que ser anterior a la de ingreso');
        }
        return true;
      }
    }
  }
};

export const empleadoPatchValidationSchema: Schema = camposOpcionales(empleadoValidationSchema);
