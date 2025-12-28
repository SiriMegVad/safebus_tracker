import 'package:flutter/material.dart';
import '../presentation/notifications_center/notifications_center.dart';
import '../presentation/driver_dashboard/driver_dashboard.dart';
import '../presentation/login_screen/login_screen.dart';
import '../presentation/live_map_view/live_map_view.dart';
import '../presentation/parent_dashboard/parent_dashboard.dart';
import '../presentation/admin_dashboard/admin_dashboard.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String notificationsCenter = '/notifications-center';
  static const String driverDashboard = '/driver-dashboard';
  static const String login = '/login-screen';
  static const String liveMapView = '/live-map-view';
  static const String parentDashboard = '/parent-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const LoginScreen(),
    notificationsCenter: (context) => const NotificationsCenter(),
    driverDashboard: (context) => const DriverDashboard(),
    login: (context) => const LoginScreen(),
    liveMapView: (context) => LiveMapView(),
    parentDashboard: (context) => const ParentDashboard(),
    adminDashboard: (context) => const AdminDashboard(),
    // TODO: Add your other routes here
  };
}