class ApiEndpoints {
  // HEALTH
  static const health = "/health";

  // AUTH
  static const sendOtp = "/auth/send-otp";
  static const verifyOtp = "/auth/verify-otp";
  static const login = "/auth/login";
  static const register = "/auth/register";

  // ADMIN
  static const adminLogin = "/admin/login";
  static String adminProfile(String id) => "/admin/profile/$id";
  static String adminChangePassword(String id) => "/admin/change-password/$id";

  // USERS
  static const userRegister = "/users/register";
  static const userMe = "/users/me";

  // PLANS
  static const plans = "/plans";
  static String plan(String id) => "/plans/$id";

  // LEADS
  static const leads = "/leads";
  static const myLeads = "/leads/myUser";
  static String lead(String id) => "/leads/$id";
  static String leadStatus(String id) => "/leads/$id/status";
  static String leadActivate(String id) => "/leads/$id/activate";

  // JOBS
  static String assignTechnician(String id) => "/jobs/leads/$id/assign";
  static const myJobs = "/jobs/jobs/my";
  static String jobStatus(String id) => "/jobs/jobs/$id/status";

  // STAFF
  static const staff = "/staff";
  static String staffRoles(String id) => "/staff/$id/roles";
  static const staffLogin = "/staff/login";
  static const staffSendOtp = "/staff/auth/send-otp";
  static const staffVerifyOtp = "/staff/auth/verify-otp";

  // PERMISSIONS
  static const permissions = "/permissions";

  // ROLES
  static const roles = "/roles";
  static String rolePermissions(String id) => "/roles/$id/permissions";

  // CONNECTIONS
  static const connections = "/connections";
  static const myConnections = "/connections/my-connections";
  static String connection(String id) => "/connections/$id";

  // TICKETS
  static const tickets = "/tickets";
  static const myTickets = "/tickets/myUser";
  static String ticketStatus(String id) => "/tickets/$id/status";

  // ISSUE CATEGORIES
  static const issueCategories = "/issue-categories/tree";

  // CSC (Common Service Center)
  static const cscStore = "/cscStore";
  static String cscStoreById(String id) => "/cscStore/$id";
  static const cscService = "/cscService";
  static String cscServiceById(String id) => "/cscService/$id";
  static const cscSlot = "/cscSlot";
  static String cscSlotForStore(String storeId, String date) => "/cscSlot/store/$storeId?date=$date";
  static const cscBooking = "/cscBooking";
  static String cscBookingById(String id) => "/cscBooking/$id";
  static String cscAvailability(String storeId, String date) => "/cscBooking/availability?storeId=$storeId&date=$date";
  static const cscBlocked = "/cscBlocked";
  static String cscBlockedById(String id) => "/cscBlocked/$id";

  // ATTENDANCE
  static const attendanceCheckIn = "/attendance/check-in";
  static const attendanceCheckOut = "/attendance/check-out";
  static const attendanceMy = "/attendance/my";

  // AADHAAR APPOINTMENTS
  static const aadhaarAppointments = "/aadhaar-appointments";
}
