# API UTH Running App

## Estructura de Endpoints

### Usuarios
- `POST /usuarios/registrar.php` - Registro de nuevos usuarios
- `POST /usuarios/login.php` - Autenticación
- `POST /usuarios/verificar.php` - Verificación de cuenta
- `GET /usuarios/perfil.php` - Obtener perfil de usuario
- `PUT /usuarios/actualizar.php` - Actualizar perfil
- `POST /usuarios/recuperar_clave.php` - Recuperación de contraseña

### Actividades
- `POST /actividades/registrar.php` - Registrar nueva actividad
- `GET /actividades/listar.php` - Listar actividades
- `DELETE /actividades/eliminar.php` - Eliminar actividad
- `GET /actividades/estadisticas.php` - Obtener estadísticas

### Amigos
- `POST /amigos/agregar.php` - Agregar amigo
- `GET /amigos/listar.php` - Listar amigos
- `GET /amigos/ranking.php` - Ver ranking

## Requisitos
- PHP 7.4+
- MySQL 5.7+
- Servidor web con soporte para .htaccess