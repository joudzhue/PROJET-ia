import 'package:flutter/material.dart';

import '../screens/dashboard_screen.dart';
import '../screens/alert_list_screen.dart';
import '../screens/change_password_screen.dart';
import '../screens/diagnosis_result_screen.dart';
import '../screens/diagnosis_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/farm_detail_screen.dart';
import '../screens/farm_form_screen.dart';
import '../screens/farm_list_screen.dart';
import '../screens/field_form_screen.dart';
import '../screens/field_list_screen.dart';
import '../screens/login_screen.dart';
import '../screens/map_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/weather_forecast_screen.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String farms = '/farms';
  static const String farmForm = '/farms/form';
  static const String farmDetail = '/farms/detail';
  static const String fields = '/fields';
  static const String fieldForm = '/fields/form';
  static const String diagnosis = '/diagnosis';
  static const String diagnosisResult = '/diagnosis/result';
  static const String map = '/map';
  static const String weatherForecast = '/weather/forecast';
  static const String alerts = '/alerts';
  static const String profile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String changePassword = '/profile/password';

  static Map<String, WidgetBuilder> get routes {
    return <String, WidgetBuilder>{
      splash: (BuildContext context) => const SplashScreen(),
      login: (BuildContext context) => const LoginScreen(),
      register: (BuildContext context) => const RegisterScreen(),
      dashboard: (BuildContext context) => const DashboardScreen(),
      alerts: (BuildContext context) => const AlertListScreen(),
      profile: (BuildContext context) => const ProfileScreen(),
      editProfile: (BuildContext context) => const EditProfileScreen(),
      changePassword: (BuildContext context) => const ChangePasswordScreen(),
      farms: (BuildContext context) => const FarmListScreen(),
      farmForm: (BuildContext context) => const FarmFormScreen(),
      farmDetail: (BuildContext context) => const FarmDetailScreen(),
      fields: (BuildContext context) => const FieldListScreen(),
      fieldForm: (BuildContext context) => const FieldFormScreen(),
      diagnosis: (BuildContext context) => const DiagnosisScreen(),
      diagnosisResult: (BuildContext context) => const DiagnosisResultScreen(),
      map: (BuildContext context) => const MapScreen(),
      weatherForecast: (BuildContext context) => const WeatherForecastScreen(),
    };
  }
}
