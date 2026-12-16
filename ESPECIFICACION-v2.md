# Especificación v2: nuevas funciones de la distribuidora

Ampliación del TP Final pedida para la defensa oral. Cada punto dice **qué problema del negocio resuelve**, **qué cambia en la base**, **qué endpoints hay** y **qué reglas se validan**.

Idea que ordena todo: una distribuidora de alimentos tiene que poder **dejar de usar** proveedores, productos, compañías o empleados sin perder su historia. Los pedidos ya facturados los referencian, así que no se pueden borrar. De ahí sale el **estado de visibilidad**, y el resto se apoya en él.

---

## 1. Estado de visibilidad (activo / inactivo)

**Problema:** `DELETE /empleados/2` falla porque el empleado tiene pedidos (FK `RESTRICT`), y aunque se pudiera borrar, se perdería quién vendió qué. Lo mismo pasa con productos, proveedores, compañías de envío y clientes.

**Solución (borrado lógico):** columna `activo BOOLEAN NOT NULL DEFAULT TRUE` en `productos`, `proveedores`, `empleados`, `clientes` y `companias_envio`.

| Endpoint | Quién | Qué hace |
|---|---|---|
| `PATCH /<recurso>/:id/estado` con `{ "activo": false }` | admin | inactiva (o reactiva con `true`) |
| `GET /<recurso>` | logueado | lista **solo los activos** |
| `GET /<recurso>?incluirInactivos=true` | admin | lista también los inactivos (si lo pide un empleado, se ignora) |
| `GET /<recurso>/:id` | logueado | devuelve el registro aunque esté inactivo (con `activo: false`), porque los pedidos viejos lo siguen mostrando |
| `DELETE /<recurso>/:id` | admin | sigue existiendo para registros **sin historial**; si tiene datos asociados, responde 400 y sugiere inactivarlo |

**Reglas:**
- Un pedido nuevo no puede usar un cliente, empleado, compañía o producto inactivo → 400.
- Un producto nuevo (o modificado) no puede quedar asociado a un proveedor inactivo → 400.
- Los pedidos viejos no cambian: siguen mostrando al empleado o producto inactivo.

## 2. Empleados

### 2.1 Fecha de nacimiento
- Columna `fecha_nacimiento DATE NOT NULL`.
- Validación: formato `AAAA-MM-DD`, fecha real, el empleado tiene que ser **mayor de 18 años** y la fecha de ingreso no puede ser anterior a la de nacimiento.

### 2.2 Inactivación y usuario vinculado
- `usuarios.id_empleado` (opcional, único) vincula la cuenta de la API con la persona.
- **Un empleado inactivo no puede iniciar sesión** (el login responde 403 "La cuenta está inactiva"). Un token emitido antes sigue valiendo hasta que vence (como mucho 1 hora).
- **Cada empleado carga pedidos a su nombre:** si un usuario con rol empleado crea un pedido, el `id_empleado` sale de su token. Si manda otro `id_empleado`, responde 403. El admin sí lo elige. Esto cierra el problema de autorización por recurso (IDOR) que estaba documentado.

### 2.3 Historial en la distribuidora
`GET /empleados/:id/historial`:

```json
{
  "empleado": { "id": 2, "nombre": "Román Riquelme", "cargo": "...", "activo": true,
                "fecha_ingreso": "2022-06-15", "antiguedad_anios": 4, "edad": 41 },
  "resumen":  { "pedidos": 3, "facturado_neto": 156450, "iva": 30690 },
  "por_estado":    [ { "estado": "Entregado", "pedidos": 1 } ],
  "por_categoria": [ { "categoria": "Bebidas Con Alcohol", "unidades": 20, "facturado_neto": 44000 } ],
  "pedidos": [ { "id": 3, "numero_factura": "...", "fecha": "...", "estado": "Enviado", "total": 105512, "cliente": "..." } ]
}
```

- Lo facturado y lo vendido por categoría **no cuentan los pedidos cancelados**.
- **Autorización por recurso:** el admin ve el historial de cualquiera; un empleado solo el suyo (si pide otro, responde 403).

## 3. Productos

### 3.1 Fecha de vencimiento
- Columna `fecha_vencimiento DATE NULL` (`NULL` = no perecedero).
- `GET /productos?vencenEnDias=30`: productos que vencen en los próximos 30 días o que ya vencieron, ordenados por fecha.
- **No se puede vender un producto vencido:** un pedido con un producto cuya fecha de vencimiento ya pasó responde 400.

### 3.2 IVA
- `productos.alicuota_iva DECIMAL(4,2)`, solo valores `0`, `10.5`, `21` o `27` (validado en la API y con CHECK en la base). Por defecto, 21.
- **El precio del producto es neto (sin IVA).**
- Al crear un pedido, cada renglón guarda la **alícuota del momento** (`pedidos_detalle.alicuota_iva`) y su `iva`. El pedido guarda `subtotal_neto`, `iva` y `total = subtotal_neto + iva`.
- Se guarda la alícuota en el renglón por la misma razón que se guarda `precio_unitario`: si mañana cambia, la factura vieja no tiene que cambiar.
- Las alícuotas de los datos de prueba son ejemplos para mostrar la función, no un criterio impositivo.

## 4. Provincia, localidad y código postal

- Tabla `provincias` (las 24 jurisdicciones) y `GET /provincias` para consultarla.
- `clientes`: `ciudad` pasa a llamarse `localidad` (se renombra la columna, los datos se conservan), y se agregan `codigo_postal` e `id_provincia`.
- `proveedores`: se agregan `localidad`, `codigo_postal` e `id_provincia`; `direccion` queda solo con la calle.
- **Código postal:** 4 dígitos (`1870`) o CPA de 8 caracteres (`B1870ABC`). Se guarda en mayúsculas.
- Filtros: `GET /clientes?localidad=quilmes`, `GET /clientes?provincia=1` (por id o por nombre). Igual en `/proveedores`.
- **Por qué una tabla y no un texto:** con texto aparecen "Bs As", "Buenos Aires" y "BsAs" como si fueran tres provincias distintas. Con una FK no se puede cargar una provincia que no existe, y se puede filtrar y cruzar.

## 5. Compañías de envío: cobertura

- Tabla intermedia `companias_envio_provincias` (relación muchos a muchos): qué provincias cubre cada compañía.
- `PUT /companias-envio/:id/cobertura` con `{ "provincias": [1, 2, 6] }` (admin): reemplaza la cobertura entera.
- `GET /companias-envio/:id` muestra la cobertura; `GET /companias-envio?provincia=6` lista las que llegan a esa provincia.
- **Regla:** un pedido (nuevo, o al cambiarle la compañía) solo puede usar una compañía **activa** que **cubra la provincia del cliente** → si no, 400.

---

## Resumen de cambios en la base

Migración `20261216180000_v2_visibilidad_iva_provincias` (escrita a mano para **no perder datos**: renombra columnas, agrega las columnas obligatorias como opcionales, completa los datos existentes y recién después las vuelve obligatorias y agrega las FK).

| Tabla | Cambios |
|---|---|
| `provincias` | nueva |
| `companias_envio_provincias` | nueva (N:M) |
| `productos` | `fecha_vencimiento`, `alicuota_iva`, `activo` |
| `empleados` | `fecha_nacimiento`, `activo` |
| `clientes` | `ciudad` → `localidad`, `codigo_postal`, `id_provincia`, `activo` |
| `proveedores` | `localidad`, `codigo_postal`, `id_provincia`, `activo` |
| `companias_envio` | `activo` |
| `pedidos` | `subtotal_neto`, `iva` |
| `pedidos_detalle` | `alicuota_iva`, `iva` |
| `usuarios` | `id_empleado` (opcional, único) |
