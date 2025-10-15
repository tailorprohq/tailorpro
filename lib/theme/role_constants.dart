import 'package:flutter/cupertino.dart';

class RoleConstants {
  static const defaultVideo = 'assets/videos/default_intro.mp4';
  static const roleVideo = 'assets/videos/role_background.mp4';
  static const fallbackDefaultImage = 'assets/images/fallback_default.png';
  static const fallbackRoleImage = 'assets/images/fallback_role.png';

  static const roles = {
    'tailor': {
      'title': 'I’m a Tailor',
      'description': 'Showcase your skills & grow your tailoring business.',
      'alignment': Alignment(-0.54, 0),
    },
    'client': {
      'title': 'I’m a Client',
      'description': 'Find expert tailors to bring your fashion ideas to life.',
      'alignment': Alignment(0.58, 0),
    },
  };
}
