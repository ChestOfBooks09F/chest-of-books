import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'models.dart';

class StoreController extends ChangeNotifier {
  StoreController(this.api);
  final StoreApi api;
  List<Book> books = [];
  List<String> categoryNames = [];
  List<CartLine> cartItems = [];
  List<Book> savedBooks = [];
  List<Address> savedAddresses = [];
  List<StoreOrder> customerOrders = [];
  Map<String, dynamic>? user;
  bool loading = false;
  String? lastError;
  int cartTotal = 0;
  int get cartCount => cartItems.fold(0, (sum, item) => sum + item.quantity);
  bool get isSignedIn => user != null && api.token != null;
  Set<String> get wishlistIds => savedBooks.map((book) => book.id).toSet();

  Future<void> initialize() async {
    await api.initialize();
    if (api.token != null) {
      try {
        user = (await api.me())['user'] as Map<String, dynamic>;
        await refreshPrivateData();
      } catch (_) {
        await api.saveToken(null);
        user = null;
      }
    }
    await refreshPublicData();
    notifyListeners();
  }

  Future<void> refreshPublicData() async {
    loading = true;
    notifyListeners();
    try {
      final values =
          await Future.wait([api.books(sort: 'popular'), api.categories()]);
      books = values[0] as List<Book>;
      categoryNames = values[1] as List<String>;
      lastError = null;
    } catch (e) {
      lastError = '$e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> refreshPrivateData() async {
    if (!isSignedIn) return;
    await Future.wait([
      refreshCart(),
      refreshWishlist(),
      refreshAddresses(),
      refreshOrders()
    ]);
  }

  Future<void> search(
      {String query = '',
      String category = '',
      String sort = 'popular'}) async {
    loading = true;
    notifyListeners();
    try {
      books = await api.books(query: query, category: category, sort: sort);
      lastError = null;
    } catch (e) {
      lastError = '$e';
    }
    loading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final response = await api.login(email, password);
    user = (response['user'] as Map).cast<String, dynamic>();
    await refreshPrivateData();
    await refreshPublicData();
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final response = await api.register(name, email, password);
    user = (response['user'] as Map).cast<String, dynamic>();
    await refreshPrivateData();
    await refreshPublicData();
    notifyListeners();
  }

  Future<void> signOut() async {
    await api.logout();
    user = null;
    cartItems = [];
    cartTotal = 0;
    savedBooks = [];
    savedAddresses = [];
    customerOrders = [];
    notifyListeners();
  }

  Future<void> updateProfile(String name, String email) async {
    final response = await api.profileUpdate({'name': name, 'email': email});
    user = (response['user'] as Map).cast<String, dynamic>();
    notifyListeners();
  }

  Future<void> refreshCart() async {
    if (!isSignedIn) return;
    final data = await api.cart();
    cartItems = (data['items'] as List? ?? []).map((entry) {
      final value = (entry as Map).cast<String, dynamic>();
      return CartLine(
          itemId: '${value['itemId']}',
          book: Book.fromJson((value['book'] as Map).cast<String, dynamic>()),
          quantity: (value['quantity'] as num).round(),
          lineTotal: (value['lineTotal'] as num).round());
    }).toList();
    cartTotal = (data['total'] as num?)?.round() ?? 0;
    notifyListeners();
  }

  Future<void> addToCart(Book book) async {
    _requireAuth();
    await api.addCart(book.id);
    await refreshCart();
  }

  Future<void> changeQuantity(CartLine line, int quantity) async {
    if (quantity < 1) {
      await removeFromCart(line);
      return;
    }
    await api.changeCart(line.itemId, quantity);
    await refreshCart();
  }

  Future<void> removeFromCart(CartLine line) async {
    await api.removeCart(line.itemId);
    await refreshCart();
  }

  Future<void> refreshWishlist() async {
    if (!isSignedIn) return;
    savedBooks = await api.wishlist();
    notifyListeners();
  }

  Future<void> toggleWishlist(Book book) async {
    _requireAuth();
    if (wishlistIds.contains(book.id)) {
      await api.unwish(book.id);
    } else {
      await api.wish(book.id);
    }
    await refreshWishlist();
  }

  Future<void> refreshAddresses() async {
    if (!isSignedIn) return;
    savedAddresses = await api.addresses();
    notifyListeners();
  }

  Future<void> addAddress(Address address) async {
    _requireAuth();
    savedAddresses = await api.addAddress(address);
    notifyListeners();
  }

  Future<void> updateAddress(Address address) async {
    savedAddresses = await api.updateAddress(address);
    notifyListeners();
  }

  Future<void> deleteAddress(Address address) async {
    savedAddresses = await api.deleteAddress(address.id);
    notifyListeners();
  }

  Future<void> refreshOrders() async {
    if (!isSignedIn) return;
    customerOrders = await api.orders();
    notifyListeners();
  }

  Future<StoreOrder> checkout(Address address, {String? idempotencyKey}) async {
    _requireAuth();
    return api.checkout(address.id, idempotencyKey: idempotencyKey);
  }

  void _requireAuth() {
    if (!isSignedIn) throw const ApiException('Sign in to continue.');
  }
}
