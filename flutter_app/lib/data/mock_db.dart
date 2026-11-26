import '../domain/user.dart';
import '../domain/organization.dart';
import '../domain/mineral.dart';
import '../domain/order.dart';
import '../domain/delivery.dart';
import '../domain/inventory.dart';
import '../domain/temporary_excavation.dart';

/// In-memory Database initialized empty with no mock production data
class MockDb {
  static final MockDb _instance = MockDb._internal();
  factory MockDb() => _instance;
  MockDb._internal() {
    _initData();
  }

  late List<User> users;
  late List<Organization> organizations;
  late List<Project> projects;
  late List<Package> packages;
  late List<SupervisorInfo> supervisors;
  late List<Mineral> minerals;
  late List<StockPoint> stockPoints;
  late List<Order> orders;
  late List<Delivery> deliveries;
  late List<InventoryBalance> inventoryBalances;
  late List<ConsumptionEntry> consumptionEntries;
  late List<TemporaryExcavationApplication> excavationApplications;

  void _initData() {
    users = [];
    organizations = [];
    projects = [];
    packages = [];
    supervisors = [];
    minerals = [];
    stockPoints = [];
    orders = [];
    deliveries = [];
    inventoryBalances = [];
    consumptionEntries = [];
    excavationApplications = [];
  }
}
