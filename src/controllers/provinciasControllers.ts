import type { Request, Response, NextFunction } from 'express';
import ProvinciasModel from '../models/provinciasModels.js';

class ProvinciasController {
  async consultar(req: Request, res: Response, next: NextFunction) {
    try {
      res.status(200).json(await ProvinciasModel.obtenerTodas());
    } catch (err) {
      next(err);
    }
  }
}

export default new ProvinciasController();
