# TP Final - Distribuidora con TypeScript y Prisma

Brian Iván Hollweg - DNI 33.769.071
Yanina Elizabeth Ovejero

Programación Backend - IPAP

Es la API del TP anterior pero pasada a TypeScript y usando Prisma en vez de escribir el SQL a mano.

## Cómo levantarlo

```bash
npm install
cp .env.example .env
```

En el `.env` hay que poner el usuario y la clave de MySQL (`DATABASE_URL` lo usa Prisma y `DB_HOST`, `DB_USER`, etc. el pool de la aplicación).
También hay que poner un `JWT_SECRET` de al menos 32 caracteres (`openssl rand -hex 32`); si falta, la API no arranca.

Para crear la base importamos `database.sql` (con XAMPP desde phpMyAdmin o con `mysql -u root -p < database.sql`).
Después:

```bash
npx prisma migrate resolve --applied 20261021142438_inicial
npx prisma migrate resolve --applied 20261216120000_usuarios
npx prisma migrate resolve --applied 20261216180000_v2_visibilidad_iva_provincias
npx prisma generate
npm run start:dev
```

Queda andando en http://localhost:3000

También se puede crear la base con `npm run db:migrate` y `npm run db:seed`.

## Carpetas

Igual que el proyecto que vimos en clase:

- `prisma/schema.prisma` los modelos de la base
- `src/routes` las rutas (`categoriasRoutes.ts`, ...)
- `src/controllers` validan y responden (`consultar`, `ingresar`, `consultarDetalle`, `actualizar`, `actualizarParcial`, `eliminar`)
- `src/models` las consultas con Prisma
- `src/config/prisma.ts` la conexión: un pool de `mariadb` que se le pasa a `PrismaMariaDb`
- `src/middleware/errores.ts` el manejo de errores

Usa `morgan` para ver las peticiones en la consola y `cors`.

## Cambios en la base

- el email del empleado y el nombre de la compañía de envío no se pueden repetir
- un producto no puede estar dos veces en el mismo pedido
- precio, stock y cantidad no pueden ser negativos (CHECK)
- cuando se hace un pedido se descuenta el stock

El diagrama está en `esquema_relacional.jpg` (se edita en `esquema_relacional.drawio`).

## Endpoints

Salvo `GET /` y `POST /auth/login`, todos piden `Authorization: Bearer <token>` (ver Capa de seguridad).


Todos tienen GET, GET por id, POST, PUT, PATCH y DELETE, y `/estadisticas/resumen`.

- `/categorias`
- `/proveedores` (`?nombre=`, `?provincia=`, `/:id/productos`)
- `/productos` (`?categoria=`, `?proveedor=`, `?precioMin=`, `?precioMax=`, `?enStock=true`, `?vencenEnDias=`, `PATCH /ajuste-precios`)
- `/empleados` (`?cargo=`, `/:id/historial`)
- `/clientes` (`?localidad=`, `?provincia=`, `?busqueda=`, `/:id/pedidos`)
- `/companias-envio` (`?provincia=`, `PUT /:id/cobertura`)
- `/provincias` (solo lectura)
- `/pedidos` (`?estado=`, `?clienteId=`, `?empleadoId=`)
- `/informes/ventas` (`?desde=` y `?hasta=`) es el informe con SQL puro

Ejemplo de pedido:

```json
{
  "numero_factura": "FAC-B-0001-00000106",
  "id_cliente": 2,
  "id_empleado": 3,
  "id_compania_envio": 1,
  "items": [
    { "id_producto": 1, "cantidad": 5 },
    { "id_producto": 9, "cantidad": 10 }
  ]
}
```

## Errores

Si hay un error de la base no se muestra, se devuelve un mensaje en JSON con 400, 404 o 500.

## Pruebas

Están en `casos_de_prueba.json`. Hay que correrlas en orden con la base recién importada.

Las respuestas del punto 3 están en `RESPUESTAS.md`.

## Capa de validación (express-validator)

Igual que en la Unidad 4:

- `src/utils/<recurso>ValidationSchema.ts`: el esquema de cada recurso (`checkSchema`). El `...PatchValidationSchema` es el mismo esquema con los campos opcionales (`camposOpcionales.ts`), para el PATCH. Los largos máximos salen de los `VarChar` de `schema.prisma`.
- `src/middleware/validaDatos.ts`: si `validationResult` trae errores responde **400** con `{ errors: [...] }`.
- En las rutas: `router.post('/', checkSchema(clienteValidationSchema, ['body']), validaDatos, controlador)`.
- Los controladores siguen con sus chequeos (ids, items del pedido, filtros) como segunda barrera.

## Capa de seguridad (bcrypt + JWT)

Lo de la Unidad 7:

- Tabla `usuarios` (`email`, `password_hash`, `rol` admin o empleado), migración `20261216120000_usuarios`.
- **bcrypt**: la contraseña se guarda como hash (`bcrypt.hash` con 12 rondas) y en el login se verifica con `bcrypt.compare`. Nunca se guarda ni se devuelve la contraseña ni el hash.
- **JWT** (`jsonwebtoken`): el login devuelve un token HS256 que dura 1 hora, con `sub` (id del usuario), `rol`, `iss` y `aud`. Al verificarlo se fija el algoritmo, el emisor y la audiencia.
- `src/middleware/auth.ts`: `autenticar` (401 si falta el token o no es válido), `permitirRoles` (403 si el rol no alcanza) y `soloAdminModifica`.
- El login responde lo mismo si el email no existe o si la contraseña está mal, así no se puede averiguar qué cuentas hay.

| Ruta | Anónimo | Empleado | Admin |
|---|---|---|---|
| `GET /`, `POST /auth/login` | sí | sí | sí |
| `GET /auth/perfil` | no | sí | sí |
| `POST /auth/registro` | no | no | sí |
| GET de cualquier recurso | no | sí | sí |
| `/clientes` y `/pedidos` (alta, modificación y baja) | no | sí | sí |
| alta, modificación y baja de categorías, proveedores, productos, empleados y compañías de envío | no | no | sí |
| `/informes/ventas` | no | no | sí |

Usuarios de prueba (están en `database.sql` y en `prisma/seed.sql`):

- `admin@distribuidora.com` / `Admin-2026!`
- `empleado@distribuidora.com` / `Empleado-2026!`

```bash
curl -X POST localhost:3000/auth/login -H 'Content-Type: application/json' \
  -d '{"email":"admin@distribuidora.com","password":"Admin-2026!"}'
# {"token":"eyJ...","rol":"admin"}
curl localhost:3000/productos -H 'Authorization: Bearer eyJ...'
```

Los casos de seguridad son `TC-S01` a `TC-S16` en `casos_de_prueba.json`.

## v2: visibilidad, IVA, vencimiento, provincias y cobertura

Detalle completo (problema, cambios en la base, endpoints y reglas) en `ESPECIFICACION-v2.md`. En corto:

- **Estado de visibilidad:** productos, proveedores, empleados, clientes y compañías tienen `activo`. `PATCH /<recurso>/:id/estado` con `{ "activo": false }` los inactiva sin borrar su historial. Las listas muestran solo los activos; el admin ve todos con `?incluirInactivos=true`. Nada inactivo se puede usar en un pedido nuevo.
- **Empleados:** `fecha_nacimiento` (mayor de 18), `GET /empleados/:id/historial` (el empleado solo ve el suyo), la cuenta de un empleado inactivo no puede iniciar sesión, y el empleado carga pedidos **a su nombre** (sale del token).
- **Productos:** `fecha_vencimiento` (no se venden vencidos, `?vencenEnDias=30`) y `alicuota_iva` (0, 10.5, 21 o 27). El precio es neto; el pedido guarda `subtotal_neto`, `iva` y `total`.
- **Domicilio:** tabla `provincias`, y `localidad`, `codigo_postal` e `id_provincia` en clientes y proveedores (`ciudad` pasó a llamarse `localidad`).
- **Cobertura:** qué provincias cubre cada compañía de envío. Un pedido solo puede usar una compañía que llegue a la provincia del cliente.

La migración `20261216180000_v2_visibilidad_iva_provincias` está escrita a mano para no perder datos (renombra `ciudad` en vez de borrarla y completa los datos existentes antes de volver obligatorias las columnas nuevas).

Los casos `TC-V01` a `TC-V49` de `casos_de_prueba.json` prueban todo esto (158 casos en total, todos verdes con la base recién importada).
