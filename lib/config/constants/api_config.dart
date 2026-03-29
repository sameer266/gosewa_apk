class ApiConfig {
  // static String baseUrl = 'https://booking.gosewa.com.np'; // production
  static String baseUrl = 'http://192.168.254.42:8000'; // local dev
  // static String baseUrl = 'http://10.10.2.170:8000'; // local dev


  // Auth
  static String loginUrl = '/api/login/';
  static String logoutUrl = '/api/logout/';
  static String signupUrl = '/api/send_otp/';
  static String verifyOTP = '/api/verify_otp/';
  static String setPassword = '/api/register_user/';
  static String onForgotPassword = '/api/forget_password/';
  static String onResetPassword = '/api/reset_password/';

  // Token
  static String tokenRefresh = '/api/token/refresh/';
  static String checkLogin = '/api/token/refresh/'; // alias used by AuthServices
  static String seatSSE = '/api/seats/sse/'; // SSE endpoint: append scheduleId

  // Profile
  static String onGetUserProfile = '/api/user_profile/';
  static String getUserDashboard = '/api/user_dashboard/';

  // Routes & Schedules
  static String allRoutes = '/api/all_routes/';
  static String popularRoutes = '/api/popular_routes/';
  static String filterBuses = '/api/filter_schedule/';
  static String getBusesInRoute = '/api/filter_schedule/';
  static String getBusesInRouteViaRouteId = '/api/routes_all_buses/';

  // Bus seats
  static String getBusSeatDetails = '/api/admin_buslayout/';

  // Bookings
  static String getBookingHistory = '/api/bus_seat_booking_list/';
  static String bookSeats = '/api/user_booking_add/';
  static String onPaymentSuccess = '/api/user_payment/';

  // Vehicles
  static String getVehicleTypes = '/api/vechicle_types/';
  static String getVehicleListViaSource = '/api/vechicle/';
  static String getVehicleList = '/api/vechicle_list/type/';
  static String getVehicleDetail = '/api/vechicle_detail/';
  static String bookVehicle = '/api/vechicle_reservation_create/';
  static String getVehicleReservations = '/api/vechicle_reservation_booking_list/';

  // Reviews
  static String submitReview = '/api/user_reviews/';

  // Notifications
  static String getNotifications = '/api/user_notification/';
  static String readNotification = '/api/user_notification/read/';
}
