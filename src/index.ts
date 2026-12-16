import express from 'express';
import cors from 'cors';
import morgan from 'morgan';
import categoriasRoutes from './routes/categoriasRoutes.js';
import proveedoresRoutes from './routes/proveedoresRoutes.js';
import productosRoutes from './routes/productosRoutes.js';
import empleadosRoutes from './routes/empleadosRoutes.js';
import clientesRoutes from './routes/clientesRoutes.js';
import companiasEnvioRoutes from './routes/companiasEnvioRoutes.js';
import pedidosRoutes from './routes/pedidosRoutes.js';
import informesRoutes from './routes/informesRoutes.js';
import authRoutes from './routes/authRoutes.js';
import provinciasRoutes from './routes/provinciasRoutes.js';
import { manejoErrores, rutaNoEncontrada } from './middleware/errores.js';
import { autenticar, permitirRoles, soloAdminModifica } from './middleware/auth.js';

const app = express();
const PORT = process.env.PORT || 3000;

// indenta el json de las respuestas (se ve ordenado en el navegador)
app.set('json spaces', 2);

app.use(morgan('dev'));
app.use(express.json());
app.use(cors());

app.get('/', (req, res) => {
  res.json({
    mensaje: 'API Distribuidora - TP6 TypeScript y Prisma',
    recursos: ['/categorias', '/proveedores', '/productos', '/empleados', '/clientes', '/companias-envio', '/pedidos', '/informes/ventas', '/provincias'],
    auth: 'POST /auth/login devuelve el token; mandarlo como Authorization: Bearer <token>'
  });
});

// capa de seguridad: matriz de permisos
//   anónimo   -> GET / y POST /auth/login
//   empleado  -> consulta todo, y carga clientes y pedidos
//   admin     -> todo (alta/modificación/baja, informes y registro de usuarios)
app.use('/auth', authRoutes);
app.use('/categorias', autenticar, soloAdminModifica, categoriasRoutes);
app.use('/proveedores', autenticar, soloAdminModifica, proveedoresRoutes);
app.use('/productos', autenticar, soloAdminModifica, productosRoutes);
app.use('/empleados', autenticar, soloAdminModifica, empleadosRoutes);
app.use('/companias-envio', autenticar, soloAdminModifica, companiasEnvioRoutes);
app.use('/clientes', autenticar, clientesRoutes);
app.use('/pedidos', autenticar, pedidosRoutes);
app.use('/informes', autenticar, permitirRoles('admin'), informesRoutes);
app.use('/provincias', autenticar, provinciasRoutes);

app.use(rutaNoEncontrada);
app.use(manejoErrores);

app.listen(PORT, () => {
  console.log(`Servidor activo en http://localhost:${PORT}`);
});
