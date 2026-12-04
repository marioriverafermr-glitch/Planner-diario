# Planner y CxC

App web personal para **agendar citas**, **llevar cuentas por cobrar con sus abonos** y **recordatorios**, con **comandos por voz en español**.

- Una sola página (`index.html`), sin instalación ni compilación.
- Se publica gratis en **GitHub Pages**.
- Base de datos compartida en **Supabase** (plan gratuito): varios dispositivos y personas ven lo mismo, con cambios en tiempo real.
- Sin Supabase configurado, funciona en **modo local** (datos solo en ese navegador), útil para probar.

## Qué hace

| Sección | Contenido |
|---|---|
| Hoy | Citas del día y de los próximos 7 días, recordatorios pendientes, total por cobrar en colones y dólares, cuentas vencidas y por vencer |
| Agenda | Citas próximas, pasadas o todas; estado pendiente / hecha / cancelada |
| Cuentas por cobrar | Cliente, documento, emisión, vencimiento, monto, abonado, saldo y estado (al día, vence en N días, vencida N días, pagada). Abonos por cuenta |
| Recordatorios | Pendientes y hechos; aviso en pantalla, por voz y notificación del navegador cuando llega la hora (con la app abierta) |

### Comandos de voz (ejemplos)

- «Agendar cita con Ana Mora mañana a las 3 de la tarde en la oficina»
- «Reunión con el banco el viernes a las 9 y media»
- «Recordame llamar a Hacienda el lunes a las 8»
- «Nueva cuenta por cobrar a Distribuidora Sol por 250 mil colones factura 1234 a 30 días»
- «Juan Pérez me debe 500 dólares vence el 20 de enero»
- «Distribuidora Sol abonó 100 mil» · «Abono de 50,000 a la factura 1234»
- «¿Qué tengo hoy / mañana / esta semana?» · «¿Cuánto me deben?» · «¿Cuáles cuentas están vencidas?»

Si el comando se entiende bien (cliente, monto, fecha, etc.), **se guarda de una vez** y aparece un aviso con el botón **Deshacer**. Si falta o hay duda en algún dato, abre el formulario ya lleno indicando qué revisar. Este guardado automático se puede apagar en **Configuración → Comandos**.
El dictado usa el reconocimiento de voz del navegador: funciona en **Chrome y Edge** (computadora y Android). En iPhone, usá el micrófono del teclado dentro del cuadro de comando.

---

## Guía para subirla a GitHub y ponerla en línea

### Paso 1 — Crear la base de datos (Supabase)

1. Entrá a <https://supabase.com>, creá una cuenta y un proyecto nuevo (región: la más cercana, p. ej. `East US`). Guardá la clave de la base que te pide.
2. En el proyecto: **SQL Editor → New query**, pegá el contenido de `supabase/schema.sql` y presioná **Run**. Esto crea las tablas `citas`, `cxc`, `abonos` y `recordatorios`, con seguridad por usuario y tiempo real.
3. **Authentication → Users → Add user → Create new user**: creá tu usuario (correo + clave). Repetí para cada persona que deba entrar.
4. **Authentication → Sign In / Providers**: desactivá *Allow new users to sign up*, para que nadie más pueda registrarse.
5. **Project Settings → API**: copiá el **Project URL** y la clave **anon public** (en proyectos nuevos puede llamarse *publishable key*). Esa clave está hecha para ir en una página pública; lo que protege los datos es la seguridad por usuario del paso 2.

### Paso 2 — Poner la configuración en la app

Abrí `index.html` y buscá el bloque `CONFIGURACIÓN` cerca del final:

```js
const SUPABASE_URL = 'https://xxxx.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOi...';
```

Pegá tus dos valores entre las comillas y guardá.
(Alternativa: dejarlos vacíos y pegarlos desde el botón **Configuración** de la app en cada dispositivo.)

### Paso 3 — Crear el repositorio en GitHub

**Opción A — desde la web (sin instalar nada)**

1. Entrá a <https://github.com/new>.
2. Nombre: `planner-cxc`. Visibilidad: **Private** si tenés GitHub Pro; si tu cuenta es gratuita, GitHub Pages necesita que sea **Public** (el código queda visible, los datos no, porque viven en Supabase con usuario y clave).
3. **Create repository** → enlace **uploading an existing file**.
4. Arrastrá `index.html`, `README.md` y la carpeta `supabase` → **Commit changes**.

**Opción B — con Git en la computadora**

```bash
cd planner-cxc
git init
git add .
git commit -m "Primera versión del planner y CxC"
git branch -M main
git remote add origin https://github.com/TU-USUARIO/planner-cxc.git
git push -u origin main
```

### Paso 4 — Publicarla con GitHub Pages

1. En el repositorio: **Settings → Pages**.
2. *Source*: **Deploy from a branch** → Branch **main**, carpeta **/ (root)** → **Save**.
3. En uno o dos minutos aparece el enlace: `https://TU-USUARIO.github.io/planner-cxc/`.
4. Abrilo, ingresá con el usuario creado en Supabase, y permití el micrófono y las notificaciones cuando el navegador lo pida (el micrófono solo funciona en https, que GitHub Pages ya da).

En el celular: abrí el enlace en Chrome → menú ⋮ → **Agregar a pantalla principal** para tenerla como app.

### Paso 5 — Actualizar

Cada cambio en `index.html` que subás (por la web con *Add file → Upload files*, o con `git push`) se publica solo en uno o dos minutos.

---

## Novedades de la versión 3

- **Estilo de app móvil:** tarjetas, barra de navegación abajo, cuadro de comando flotante y botón **+** para agregar a mano.
- **Temas:** en **Configuración → Apariencia** se elige el color (verde, azul, morado, naranja, rosa, grafito) y el modo (automático, claro, oscuro). Se recuerda en cada dispositivo.
- **Google Calendar:** cada cita y recordatorio tiene un botón que abre Google Calendar con el evento prellenado; solo hay que confirmar. No requiere permisos ni configuración.
- **Comandos:** entiende frases como «para el día de mañana», «a fin de mes», «en la tarde», «3 pm»; los abonos encuentran la cuenta por nombre parcial del cliente y aceptan «pagó todo»; «recordame cobrarle a X el lunes» crea un recordatorio ligado a la cuenta.
- **App instalable:** incluye `manifest.json` e íconos para instalarla desde Chrome.

## Novedades de la versión 4

- **Cotizaciones:** pestaña nueva con cliente, detalle, monto, moneda, fecha y estado (pendiente, aceptada, rechazada). El botón **Aceptar y pasar a cobros** la convierte en cuenta por cobrar. Requiere la tabla `cotizaciones` (incluida en `supabase/schema.sql`).
- **Citas con monto:** al agendar una cita se puede indicar cuánto se va a cobrar; eso crea una cotización ligada a la cita.
- **Estilo transparente:** en **Configuración → Apariencia → Estilo** se activa el modo de vidrio sobre un fondo; hay fondos incluidos y se puede subir una imagen propia (se guarda solo en ese dispositivo).
- **Más comandos:** «Cita con Ana mañana a las 3 por 50 mil colones», «Cotización para Juan Pérez por 150 mil de diseño de logo», «Aceptar la cotización de Juan», «Pasar la cita con Ana para el lunes a las 10», «Mover el recordatorio del marchamo al 20», «Cancelar la reunión del viernes», «Marcar hecha la cita con Ana», «Ya llamé a Hacienda», «¿Cuánto me debe Juan Pérez?», «¿Qué citas tengo con Ana?», «¿Cuánto voy a cobrar esta semana?».

## App hermana: Contador de cubas libres

En la carpeta `cubas/` hay una segunda app, publicada en `https://TU-USUARIO.github.io/planner-cxc/cubas/`. Es un contador manual de cubas libres por persona: se agregan personas y a cada una se le suma o resta con los botones **+** y **−**; el contador es acumulado y se reinicia a mano (por persona o todos). Usa la misma base de datos y los mismos usuarios (tabla `cubas_personas`), comparte la sesión y el tema del Planner, y se puede instalar como app aparte. Desde el Planner se abre en **Configuración → Otras apps**.

## Límites conocidos

- Los avisos de recordatorios salen **mientras la app esté abierta** (en una pestaña o en la pantalla principal). Avisos con la app cerrada requieren notificaciones push con un servidor; se puede agregar después.
- El intérprete de voz entiende frases comunes en español (fechas como «mañana», «el viernes», «15 de diciembre», «en 3 días»; horas como «a las 3 de la tarde», «9 y media»; montos como «250 mil», «1.250.000», «500 dólares»). Si algo sale mal, se corrige en el formulario antes de guardar.
- Sin hora y sin «de la mañana/tarde», las horas de 1 a 6 se interpretan como de la tarde.
- Montos en colones (₡) o dólares ($), mostrados con coma de miles y punto decimal.

## Respaldo

**Configuración → Copiar respaldo (JSON)** copia todos los datos al portapapeles. En Supabase también podés exportar cada tabla a CSV desde *Table Editor*.
