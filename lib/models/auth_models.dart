/// Usuario autenticado devuelto por `/api/v1/auth/*`.
class AuthUser {
  const AuthUser({
    required this.id,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.nivelPartida,
    required this.xpTotal,
    required this.nivelActual,
    required this.rachaActual,
    required this.mejorRacha,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String,
      correo: json['correo'] as String?,
      rol: (json['rol'] as String?) ?? 'estudiante',
      nivelPartida: json['nivel_partida'] as String?,
      xpTotal: (json['xp_total'] as num?)?.toInt() ?? 0,
      nivelActual: (json['nivel_actual'] as num?)?.toInt() ?? 1,
      rachaActual: (json['racha_actual'] as num?)?.toInt() ?? 0,
      mejorRacha: (json['mejor_racha'] as num?)?.toInt() ?? 0,
    );
  }

  final int id;
  final String nombre;
  final String? correo;
  final String rol;
  final String? nivelPartida;
  final int xpTotal;
  final int nivelActual;
  final int rachaActual;
  final int mejorRacha;
}

/// Respuesta de autenticación con token JWT y datos del usuario.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.usuario,
  });

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      usuario: AuthUser.fromJson(json['usuario'] as Map<String, dynamic>),
    );
  }

  final String accessToken;
  final AuthUser usuario;
}
