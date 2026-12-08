# Configuración y publicación

La página es estática: no necesita servidor, compilación ni instalar paquetes. Para cuentas, listas e imágenes usa Supabase como servicio externo gratuito. Completa estos pasos una vez antes de publicar.

## 1. Crear la base de datos

1. Crea un proyecto en [supabase.com](https://supabase.com/) y espera a que termine de prepararse.
2. En el panel del proyecto, abre **SQL Editor**, crea una consulta, pega el contenido de `supabase-setup.sql` y ejecútala.
3. En **Project Settings → API** copia la **Project URL** y la clave pública **anon / publishable**. Nunca uses ni publiques la clave `service_role` o `secret`.
4. En `index.html`, reemplaza `TU_SUPABASE_URL` y `TU_SUPABASE_ANON_KEY` por esos dos valores.

La clave pública está pensada para usarse en el navegador; las políticas RLS del SQL son las que impiden que una cuenta modifique opciones de otras personas. Los nombres e imágenes son visibles para cualquier cuenta registrada en este proyecto. El bucket de imágenes es público para poder mostrar las fotos en la página, así que no suban imágenes privadas.

## 2. Configurar el código de acceso por correo

La página no usa contraseñas. En la primera pantalla, cada persona escribe su nombre y correo. En **Iniciar sesión** debe usar el mismo nombre registrado y el correo de su cuenta. Supabase genera una clave temporal de seis dígitos y la envía a ese correo; en la segunda pantalla se introduce la clave para entrar. En **Authentication → Email Templates**, configura las plantillas **Confirm signup** y **Magic Link** para mostrar el código. En el cuerpo de ambas puedes usar, por ejemplo:

```text
Tu clave temporal para el Intercambio Familiar es: {{ .Token }}
Si no solicitaste esta clave, ignora este correo.
```

En **Authentication → Providers → Email**, deja habilitado el proveedor de correo. El envío predeterminado de Supabase tiene límites y puede no entregar mensajes a todos los correos; para uso familiar configura un proveedor SMTP propio en **Project Settings → Authentication → SMTP Settings** (el nombre de la sección puede variar). La cuenta SMTP la proporciona un servicio de correo; no es la contraseña de la base de datos.

En **Authentication → URL Configuration**, configura la dirección publicada como **Site URL**. Comparte la página solo con tu familia. El registro está abierto y cualquier cuenta creada en este proyecto podrá ver las listas, según lo solicitado.

## 3. Publicar como página estática

Sube `index.html` a la raíz del repositorio de GitHub junto con estos archivos. En GitHub abre **Settings → Pages**, elige la rama y la carpeta raíz (`/root`) y guarda. GitHub Pages publicará el HTML sin backend ni pasos de compilación. También se puede alojar en cualquier servicio de páginas estáticas.

Si abres el HTML antes de configurar Supabase, se mostrará un aviso y el acceso permanecerá desactivado. Después de configurar el proyecto y el envío de correo, prueba crear una cuenta, recibir y usar la clave temporal, guardar una opción con imagen y verificar con otra cuenta que solo aparecen botones de edición en las opciones propias.

El apartado **Apoyar a mi tortuga** usa las tablas `turtle_comments` y `turtle_support` incluidas en `supabase-setup.sql`. Cada cuenta puede publicar comentarios visibles para todos, eliminar sus propios comentarios y activar o quitar un único corazón.
