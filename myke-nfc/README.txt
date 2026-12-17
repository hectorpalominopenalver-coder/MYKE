MYKE NFC — INSTRUCCIONES DE INSTALACIÓN
========================================

QUÉ INCLUYE
- index.html: panel web con dos botones, historial, resumen diario y deshacer.
- schema.sql: tabla y permisos de Supabase.
- manifest.webmanifest y sw.js: soporte básico para instalar la web como PWA.

IMPORTANTE
Esta aplicación queda funcional al conectarla a un proyecto Supabase y publicarla
en un alojamiento HTTPS. Los registros son compartidos entre todos los móviles
que usen la misma URL y configuración. No necesita instalar una app nativa.

1) CREAR LA BASE DE DATOS (GRATUITA)
- Entra en https://supabase.com/ y crea un proyecto.
- Abre SQL Editor > New query.
- Copia todo el contenido de schema.sql, pégalo y pulsa Run.
- En Project Settings > API (o Connect), copia:
  * Project URL
  * Publishable key (o la anon/public legacy key)
- NO uses nunca la secret key ni service_role en el navegador.

2) PUBLICAR LA WEB
Opción sencilla: Netlify Drop
- Descomprime el ZIP en tu ordenador.
- Entra en https://app.netlify.com/drop
- Arrastra la carpeta myke-nfc (la que contiene index.html).
- Netlify publicará una URL HTTPS. Conserva esa URL: será la del NFC.
También puedes usar GitHub Pages, Cloudflare Pages o Vercel.

3) CONECTAR
- Abre la URL publicada en el móvil.
- Introduce Project URL, clave pública y tu nombre.
- Pulsa “Conectar y guardar”.
- En cada otro móvil abre la misma URL y configura la misma URL/clave,
  pero introduce el nombre de esa persona.
- Cada dispositivo conserva su nombre y configuración localmente.

4) PROGRAMAR EL TAG NFC
- Instala NFC Tools en Android.
- Write > Add a record > URL/URI.
- Pega la URL HTTPS publicada.
- Pulsa Write y acerca el móvil al tag NTAG213/215/216.
- Prueba acercando el móvil bloqueado/desbloqueado según su configuración NFC.
  Normalmente Android mostrará una notificación para abrir el enlace.

USO
- “Dar comida” crea un evento de tipo feed.
- “Empezar lata” crea un evento de tipo can.
- El historial aparece del más reciente al más antiguo.
- El resumen cuenta ambos tipos en el día local del dispositivo.
- “Deshacer último” elimina el registro más reciente de toda la familia.
  Úsalo con cuidado: no hay papelera ni autenticación por persona.

PRIVACIDAD Y LIMITACIONES
- El SQL permite lectura, inserción y borrado a cualquier visitante que tenga
  la URL y la clave pública. Es adecuado para un registro doméstico sencillo,
  no para información sensible ni para un servicio público.
- El nombre identifica lo que cada persona escribe; no verifica su identidad.
- El historial carga los 150 registros más recientes y se actualiza cada 12 s
  mientras la página está abierta.
- Necesita internet para sincronizar. Si no hay conexión, no se guarda en cola.
- La hora se genera en el servidor (Supabase) y se muestra en hora local.

PERSONALIZACIÓN
Puedes cambiar colores, textos y comportamiento editando index.html.
