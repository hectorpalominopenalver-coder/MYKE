MYKE NFC — PANEL INTEGRAL DE CUIDADOS · INSTRUCCIONES
=====================================================

QUÉ INCLUYE
- index.html: panel web con 4 pestañas (Alimentación, Arenero,
  Cuidados, Historial), recordatorios y estadísticas.
- migration_v2.sql: ampliación del esquema (ejecutar una sola vez).
- schema.sql: esquema inicial (solo para instalaciones nuevas).
- manifest.webmanifest y sw.js: PWA instalable + caché actualizable.
- README.txt: este archivo.

1) BASE DE DATOS (Supabase, gratuita)
- Entra en https://supabase.com/ y abre tu proyecto.
- SQL Editor > New query > pega migration_v2.sql > Run.
  * Es idempotente: se puede repetir sin peligro.
  * NO borra ni sobrescribe los registros existentes.
  * Añade columnas (notes, amount, unit, client_ref), amplía los
    tipos de evento, crea reminder_settings y la función
    myke_last_by_type().
- Si es una instalación NUEVA, ejecuta antes schema.sql.
- En Settings > API Keys copia:
  * Project URL
  * Publishable key (nunca la secret key ni service_role)

2) CONFIGURACIÓN DE LA WEB
- Abre index.html y sustituye estas dos constantes del script:
    DEFAULT_URL  = 'https://TU-REF.supabase.co'
    DEFAULT_KEY  = 'sb_publishable_...'
  (La web no pide URL ni clave: cada móvil solo escribe su nombre
  y la web se conecta sola. El nombre queda guardado en ese móvil.)
- Comprobación: la web debe mostrar "Sincronizado" arriba a la derecha.

3) PUBLICAR
Opción A — GitHub + Vercel (automático)
  - Sube la carpeta al repositorio y hace push a la rama main.
  - En Vercel: proyecto > Settings > Git > conecta el repositorio.
  - Cada push despliega solo.
Opción B — Vercel CLI
  npx vercel deploy --prod --yes --create-if-missing --non-interactive \
    --project myke-nfc --scope hepape --token=TU_TOKEN
  (En modo no interactivo es OBLIGATORIO --create-if-missing;
  sin eso el comando se queda esperando y no imprime nada.)
Opción C — Netlify Drop: arrastra la carpeta en https://app.netlify.com/drop

4) PONER EN MARCHA CADA MÓVIL
- Abre la URL publicada (o acerca el móvil al tag NFC).
- Escribe tu nombre > "Empezar". Eso es todo.
- Cada dispositivo recuerda su nombre y firma sus registros.

5) TAG NFC
- Instala NFC Tools (Android) > Write > Add a record > URL/URI.
- Pega la URL publicada, por ejemplo:
    https://myke-nfc.vercel.app
- Pulsos específicos (abren una sección directa):
    https://myke-nfc.vercel.app/?tab=food    Alimentación
    https://myke-nfc.vercel.app/?tab=litter  Arenero
    https://myke-nfc.vercel.app/?tab=care    Cuidados
    https://myke-nfc.vercel.app/?tab=history Historial

6) USO
- Alimentación: 🥣 Dar comida / 🥫 Empezar lata, con resumen de hoy
  y últimos registros. "＋ Añadir cantidad o nota" abre campos
  opcionales que se aplican al siguiente botón pulsado.
- Arenero: 🧹 Retirar deposiciones y 🪴 Cambiar sustrato (completo
  o parcial), observaciones opcionales, resumen con "última limpieza",
  "último cambio" y tiempo transcurrido.
- Cuidados: 🍯 malta, 🦷 alga dental, 🥤 Leonardo Drink, 💧 agua a
  la comida (ml o cucharadas), 🐟 aceite de salmón (tu dosis).
- Historial: todos los registros con filtros por categoría, fechas y
  persona, estadísticas y "Deshacer último" (borra el registro más
  reciente de la lista filtrada, con confirmación).
- ⚙️ (cabecera): recordatorios. Cada actividad se activa por
  separado con su frecuencia en días. NINGUNA frecuencia ni dosis
  viene predefinida: todo arranca desactivado. El estado se calcula
  con los registros REALES compartidos por todos los móviles, así que
  si alguien registra una administración, el resto se actualiza en
  unos segundos (refresco cada 12 s).
- Avisos: "🔔 Activar avisos del navegador" da permiso para
  notificaciones del sistema; avisa como máximo una vez al día por
  actividad pendiente.

7) PRIVACIDAD Y SEGURIDAD
- La web solo usa la clave pública (publishable/anon). No metas
  nunca la service_role/secret en el navegador.
- RLS con políticas de uso doméstico: cualquier visitante con la URL
  y la clave pública puede leer, crear y borrar. Adecuado para
  registros familiares, NO para datos sensibles.
- Los nombres identifican quién registra, no verifican identidad.
- Las fechas se guardan en UTC (timestamptz) y se muestran en hora
  local de cada dispositivo.
- client_ref (uuid por acción) evita duplicados por reintentos.

8) MIGRACIÓN Y DATOS EXISTENTES
- migration_v2.sql solo AÑADE: columnas, constraints, tabla de
  recordatorios y función. Los registros antiguos siguen visibles.
- Si algo falla con "Falta la migración", vuelve a ejecutar
  migration_v2.sql en el SQL Editor.

PERSONALIZACIÓN
- Colores, textos y comportamiento: edita index.html.
- Nuevos tipos de actividad: añade la entrada en el CHECK del SQL,
  en el objeto ACT y en ORDER dentro de index.html.
