import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'api_client.dart';
import 'models.dart';
import 'store_controller.dart';
import 'theme.dart';

void main() => runApp(const ChestOfBooksApp());

class ChestOfBooksApp extends StatefulWidget {
  const ChestOfBooksApp({super.key});
  @override
  State<ChestOfBooksApp> createState() => _ChestOfBooksAppState();
}

class _ChestOfBooksAppState extends State<ChestOfBooksApp> {
  late final StoreController store = StoreController(StoreApi());
  late final Future<void> startup = store.initialize();
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ChestOfBooks',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: FutureBuilder<void>(
            future: startup,
            builder: (context, snapshot) =>
                snapshot.connectionState != ConnectionState.done
                    ? const SplashPage()
                    : RootShell(store: store)),
      );
}

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
          body: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
                color: Brand.accent, borderRadius: BorderRadius.circular(4)),
            child: const Icon(Icons.menu_book_rounded,
                size: 38, color: Brand.background)),
        const SizedBox(height: 18),
        const Text('ChestOfBooks',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('A good story is always close.',
            style: TextStyle(color: Brand.muted)),
        const SizedBox(height: 26),
        const SizedBox(
            width: 20,
            height: 20,
            child:
                CircularProgressIndicator(strokeWidth: 2, color: Brand.accent)),
      ])));
}

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.store});
  final StoreController store;
  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.of(context).size.width < 380;
    return AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) => Scaffold(
              appBar: AppBar(
                  title: narrow
                      ? const Icon(Icons.menu_book_rounded, color: Brand.accent)
                      : const BrandTitle(),
                  actions: [
                    IconButton(
                        tooltip: 'Search books',
                        onPressed: () => setState(() => tab = 1),
                        icon: const Icon(Icons.search_rounded)),
                    IconButton(
                        tooltip: 'Shopping bag',
                        onPressed: () => setState(() => tab = 3),
                        icon: _CountIcon(
                            count: widget.store.cartCount,
                            icon: Icons.shopping_bag_outlined)),
                    const SizedBox(width: 7)
                  ]),
              // Only the active page should own the inherited primary scroll
              // controller. IndexedStack keeps the other pages mounted, so they
              // opt out to avoid multiple attached ScrollPositions.
              body: PrimaryScrollController.none(
                  child: LayoutBuilder(builder: (context, constraints) {
                final pages = [
                  HomePage(
                      store: widget.store,
                      onBrowse: () => setState(() => tab = 1)),
                  CatalogPage(store: widget.store),
                  WishlistPage(store: widget.store),
                  CartPage(store: widget.store),
                  ProfilePage(store: widget.store)
                ];
                if (constraints.maxWidth < 900)
                  return IndexedStack(index: tab, children: pages);
                final extended = constraints.maxWidth >= 1200;
                return Row(children: [
                  NavigationRail(
                    extended: extended,
                    labelType: extended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    selectedIndex: tab,
                    onDestinationSelected: (value) =>
                        setState(() => tab = value),
                    destinations: const [
                      NavigationRailDestination(
                          icon: Icon(Icons.home_outlined),
                          selectedIcon: Icon(Icons.home_rounded),
                          label: Text('Home')),
                      NavigationRailDestination(
                          icon: Icon(Icons.search_rounded),
                          label: Text('Explore')),
                      NavigationRailDestination(
                          icon: Icon(Icons.favorite_border_rounded),
                          selectedIcon: Icon(Icons.favorite_rounded),
                          label: Text('Wishlist')),
                      NavigationRailDestination(
                          icon: Icon(Icons.shopping_bag_outlined),
                          selectedIcon: Icon(Icons.shopping_bag_rounded),
                          label: Text('Cart')),
                      NavigationRailDestination(
                          icon: Icon(Icons.person_outline_rounded),
                          selectedIcon: Icon(Icons.person_rounded),
                          label: Text('Profile')),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                      child: Center(
                          child: ConstrainedBox(
                              constraints:
                                  const BoxConstraints(maxWidth: 1240),
                              child:
                                  IndexedStack(index: tab, children: pages)))),
                ]);
              })),
              bottomNavigationBar: MediaQuery.of(context).size.width >= 900
                  ? null
                  : NavigationBar(
                      selectedIndex: tab,
                      onDestinationSelected: (value) =>
                          setState(() => tab = value),
                      destinations: const [
                          NavigationDestination(
                              icon: Icon(Icons.home_outlined),
                              selectedIcon: Icon(Icons.home_rounded),
                              label: 'Home'),
                          NavigationDestination(
                              icon: Icon(Icons.search_rounded),
                              label: 'Explore'),
                          NavigationDestination(
                              icon: Icon(Icons.favorite_border_rounded),
                              selectedIcon: Icon(Icons.favorite_rounded),
                              label: 'Wishlist'),
                          NavigationDestination(
                              icon: Icon(Icons.shopping_bag_outlined),
                              selectedIcon: Icon(Icons.shopping_bag_rounded),
                              label: 'Cart'),
                          NavigationDestination(
                              icon: Icon(Icons.person_outline_rounded),
                              selectedIcon: Icon(Icons.person_rounded),
                              label: 'Profile'),
                        ]),
            ));
  }
}

class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
                color: Brand.accent, borderRadius: BorderRadius.circular(3)),
            child: const Icon(Icons.menu_book_rounded,
                size: 19, color: Brand.background)),
        const SizedBox(width: 9),
        const Flexible(
            child: Text('ChestOfBooks',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.5)))
      ]);
}

class _CountIcon extends StatelessWidget {
  const _CountIcon({required this.count, required this.icon});
  final int count;
  final IconData icon;
  @override
  Widget build(BuildContext context) =>
      Stack(clipBehavior: Clip.none, children: [
        Icon(icon),
        if (count > 0)
          Positioned(
              right: -7,
              top: -7,
              child: Container(
                  padding: const EdgeInsets.all(3),
                  constraints:
                      const BoxConstraints(minWidth: 17, minHeight: 17),
                  decoration: const BoxDecoration(
                      color: Brand.accent, shape: BoxShape.circle),
                  child: Text('$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Brand.background,
                          fontSize: 9,
                          fontWeight: FontWeight.w800))))
      ]);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store, required this.onBrowse});
  final StoreController store;
  final VoidCallback onBrowse;
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Book> newest = [];
  Book? get editorialBook {
    for (final book in widget.store.books) {
      if (book.featured && book.coverUrl.isNotEmpty) return book;
    }
    for (final book in widget.store.books) {
      if (book.coverUrl.isNotEmpty) return book;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _loadNew();
  }

  Future<void> _loadNew() async {
    try {
      final values = await widget.store.api.books(sort: 'newest');
      if (mounted) setState(() => newest = values.take(8).toList());
    } catch (_) {}
  }

  List<Book> get recommended {
    final values = [...widget.store.books];
    values.sort((a, b) => b.rating.compareTo(a.rating));
    return values.take(8).toList();
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
      color: Brand.accent,
      onRefresh: () async {
        await widget.store.refreshPublicData();
        await _loadNew();
      },
      child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
          children: [
            Text('GOOD ${_timeGreeting().toUpperCase()}',
                style: const TextStyle(
                    color: Brand.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5)),
            const SizedBox(height: 6),
            Text(
                widget.store.isSignedIn
                    ? 'Welcome, ${widget.store.user?['name']?.toString().split(' ').first ?? 'reader'}.'
                    : 'Find your next favorite.',
                style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 30,
                    height: 1.12,
                    fontWeight: FontWeight.w500,
                    letterSpacing: -.4)),
            const SizedBox(height: 7),
            const Text('Thoughtful reads, delivered to your door.',
                style: TextStyle(fontSize: 12, color: Brand.muted)),
            const SizedBox(height: 22),
            GestureDetector(
                onTap: widget.onBrowse,
                child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: Brand.darkBackground,
                        borderRadius: BorderRadius.circular(4)),
                    child: Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Text('A LITTLE TIME FOR A BIG STORY',
                                style: TextStyle(
                                    color: Brand.accent,
                                    fontSize: 9,
                                    letterSpacing: 1.1,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            const Text('Stories to come\nhome to.',
                                style: TextStyle(
                                    color: Brand.darkText,
                                    fontFamily: 'serif',
                                    fontSize: 25,
                                    height: 1.13,
                                    fontWeight: FontWeight.w500)),
                            const SizedBox(height: 14),
                            const Text('Browse the collection  →',
                                style: TextStyle(
                                    color: Brand.darkMuted, fontSize: 11))
                          ])),
                      const SizedBox(width: 14),
                      Container(
                          width: 88,
                          height: 126,
                          color: Brand.darkSurface,
                          child: editorialBook == null
                              ? const Icon(Icons.auto_stories_rounded,
                                  size: 38, color: Brand.accent)
                              : ClipRect(
                                  child: BookCover(book: editorialBook!)))
                    ]))),
            const SizedBox(height: 25),
            SectionHeading(
                title: 'Browse categories',
                action: 'See all',
                onTap: widget.onBrowse),
            const SizedBox(height: 12),
            if (widget.store.categoryNames.isEmpty)
              const SmallLoader()
            else
              SizedBox(
                  height: 39,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.store.categoryNames.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) => ActionChip(
                          label: Text(widget.store.categoryNames[i]),
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => CategoryBooksPage(
                                      store: widget.store,
                                      category:
                                          widget.store.categoryNames[i]))),
                          backgroundColor: Brand.surface,
                          side: const BorderSide(color: Brand.border),
                          labelStyle:
                              const TextStyle(color: Brand.text, fontSize: 11),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4))))),
            if (widget.store.books.any((book) => book.featured)) ...[
              const SizedBox(height: 22),
              SectionHeading(
                  title: 'Staff picks',
                  action: 'See all',
                  onTap: widget.onBrowse),
              const SizedBox(height: 12),
              SizedBox(
                  height: 268,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.store.books
                          .where((book) => book.featured)
                          .take(8)
                          .length,
                      separatorBuilder: (_, __) => const SizedBox(width: 16),
                      itemBuilder: (context, i) => SizedBox(
                          width: 145,
                          child: BookCard(
                              store: widget.store,
                              book: widget.store.books
                                  .where((book) => book.featured)
                                  .elementAt(i)))))
            ],
            const SizedBox(height: 24),
            SectionHeading(
                title: 'Reader favourites',
                action: 'Explore',
                onTap: widget.onBrowse),
            const SizedBox(height: 12),
            if (widget.store.loading && widget.store.books.isEmpty)
              const SmallLoader()
            else if (widget.store.books.isEmpty)
              EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'Books will be here soon',
                  detail: widget.store.lastError ??
                      'Refresh to check the catalog again.',
                  action: 'Refresh',
                  onAction: widget.store.refreshPublicData)
            else
              SizedBox(
                  height: 268,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: widget.store.books.take(8).length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                          width: 145,
                          child: BookCard(
                              store: widget.store,
                              book: widget.store.books[i])))),
            if (recommended.isNotEmpty) ...[
              const SizedBox(height: 22),
              const SectionHeading(title: 'Recommended for you'),
              const SizedBox(height: 12),
              SizedBox(
                  height: 268,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recommended.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                          width: 145,
                          child: BookCard(
                              store: widget.store, book: recommended[i]))))
            ],
            const SizedBox(height: 22),
            SectionHeading(
                title: 'New arrivals',
                action: 'Browse all',
                onTap: widget.onBrowse),
            const SizedBox(height: 12),
            if (newest.isEmpty)
              const SmallLoader()
            else
              SizedBox(
                  height: 268,
                  child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: newest.take(8).length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                          width: 145,
                          child:
                              BookCard(store: widget.store, book: newest[i])))),
            const SizedBox(height: 25),
            Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    border: Border.all(color: Brand.border),
                    borderRadius: BorderRadius.circular(4)),
                child: const Row(children: [
                  Icon(Icons.local_shipping_outlined, color: Brand.accent),
                  SizedBox(width: 12),
                  Expanded(
                      child: Text(
                          'Every order is delivered with Cash on Delivery.',
                          style: TextStyle(color: Brand.muted, fontSize: 11)))
                ])),
          ]));
  String _timeGreeting() {
    final hour = DateTime.now().hour;
    return hour < 12
        ? 'morning'
        : hour < 17
            ? 'afternoon'
            : 'evening';
  }
}

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.store});
  final StoreController store;
  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final searchController = TextEditingController();
  Timer? debounce;
  String category = '', author = '', sort = 'popular';
  List<Book> results = [];
  List<String> authors = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    _fetch();
    widget.store.api.authors().then((value) {
      if (mounted) setState(() => authors = value);
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _fetch() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      results = await widget.store.api.books(
          query: searchController.text.trim(),
          category: category,
          author: author,
          sort: sort);
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => loading = false);
  }

  void _changed() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 350), _fetch);
  }

  @override
  Widget build(BuildContext context) =>
      ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 28), children: [
        const Text('THE BOOKSHELF',
            style: TextStyle(
                color: Brand.accent,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4)),
        const SizedBox(height: 5),
        const Text('Explore books',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        TextField(
            controller: searchController,
            onChanged: (_) => _changed(),
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _fetch(),
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: 'Title, author, or genre',
                suffixIcon: searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          searchController.clear();
                          _fetch();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded)))),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, constraints) {
          final categoryField = DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem(
                    value: '', child: Text('All categories')),
                ...widget.store.categoryNames.map((name) =>
                    DropdownMenuItem(value: name, child: Text(name)))
              ],
              onChanged: (value) {
                category = value ?? '';
                _fetch();
              });
          final sortField = DropdownButtonFormField<String>(
              value: sort,
              decoration: const InputDecoration(labelText: 'Sort by'),
              items: const [
                DropdownMenuItem(
                    value: 'popular', child: Text('Popularity')),
                DropdownMenuItem(
                    value: 'price_asc', child: Text('Price: low first')),
                DropdownMenuItem(
                    value: 'price_desc', child: Text('Price: high first')),
                DropdownMenuItem(
                    value: 'newest', child: Text('Release date')),
                DropdownMenuItem(value: 'rating', child: Text('Rating'))
              ],
              onChanged: (value) {
                sort = value ?? 'popular';
                _fetch();
              });
          if (constraints.maxWidth < 430) {
            return Column(children: [
              SizedBox(width: double.infinity, child: categoryField),
              const SizedBox(height: 10),
              SizedBox(width: double.infinity, child: sortField),
            ]);
          }
          return Row(children: [
            Expanded(child: categoryField),
            const SizedBox(width: 10),
            Expanded(child: sortField)
          ]);
        }),
        const SizedBox(height: 16),
        if (loading)
          const SmallLoader()
        else if (error != null)
          EmptyState(
              icon: Icons.wifi_off_rounded,
              title: 'Could not load books',
              detail: error!,
              action: 'Try again',
              onAction: _fetch)
        else if (results.isEmpty)
          const EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No books found',
              detail: 'Try another title or clear your filters.')
        else
          LayoutBuilder(builder: (context, constraints) {
            final columns = constraints.maxWidth < 560
                ? 2
                : constraints.maxWidth < 1000
                    ? 3
                    : 4;
            const spacing = 14.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            final height =
                math.min(math.max(width * 1.8, 250.0), 470.0);
            return Wrap(
                spacing: spacing,
                runSpacing: 15,
                children: results
                    .map((book) => SizedBox(
                        width: width,
                        height: height,
                        child: BookCard(
                            store: widget.store, book: book, grid: true)))
                    .toList());
          }),
        if (authors.isNotEmpty) ...[
          const SizedBox(height: 17),
          const SectionHeading(title: 'Browse by author'),
          const SizedBox(height: 7),
          SizedBox(
              height: 39,
              child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: authors.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 7),
                  itemBuilder: (context, i) {
                    final name = i == 0 ? '' : authors[i - 1];
                    final label = i == 0 ? 'All authors' : name;
                    return ActionChip(
                        label: Text(label),
                        onPressed: () {
                          author = name;
                          _fetch();
                        },
                        backgroundColor: author == name
                            ? Brand.accent.withOpacity(.14)
                            : Brand.surface,
                        side: BorderSide(
                            color:
                                author == name ? Brand.accent : Brand.border),
                        labelStyle: TextStyle(
                            color: author == name ? Brand.accent : Brand.text,
                            fontSize: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)));
                  })),
          TextButton.icon(
              onPressed: () {
                searchController.clear();
                category = '';
                author = '';
                sort = 'popular';
                _fetch();
              },
              icon: const Icon(Icons.restart_alt_rounded, size: 17),
              label: const Text('Clear filters'))
        ],
      ]);
}

class CategoryBooksPage extends StatefulWidget {
  const CategoryBooksPage(
      {super.key, required this.store, required this.category});
  final StoreController store;
  final String category;
  @override
  State<CategoryBooksPage> createState() => _CategoryBooksPageState();
}

class _CategoryBooksPageState extends State<CategoryBooksPage> {
  List<Book> books = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      books = await widget.store.api.books(category: widget.category);
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: loading
          ? const SmallLoader()
          : error != null
              ? Center(
                  child:
                      Text(error!, style: const TextStyle(color: Brand.muted)))
              : books.isEmpty
                  ? const EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: 'No books in this collection yet',
                      detail: 'Check back soon for new titles.')
                  : LayoutBuilder(builder: (context, constraints) {
                      final columns = constraints.maxWidth < 560
                          ? 2
                          : constraints.maxWidth < 900
                              ? 3
                              : constraints.maxWidth < 1300
                                  ? 4
                                  : 5;
                      return GridView.builder(
                          padding: const EdgeInsets.all(18),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 14,
                                  mainAxisSpacing: 14,
                                  childAspectRatio: .56),
                          itemCount: books.length,
                          itemBuilder: (context, i) => BookCard(
                              store: widget.store, book: books[i], grid: true));
                    }));
}

class BookCard extends StatelessWidget {
  const BookCard(
      {super.key, required this.store, required this.book, this.grid = false});
  final StoreController store;
  final Book book;
  final bool grid;
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => BookDetailPage(store: store, book: book))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              child: Stack(children: [
            Positioned.fill(
                child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: BookCover(book: book))),
            Positioned(
                right: 5,
                top: 5,
                child: Material(
                  color: Brand.background.withOpacity(.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _wishlist(context),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(
                            store.wishlistIds.contains(book.id)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 16,
                            color: store.wishlistIds.contains(book.id)
                                ? Brand.accent
                                : Brand.text),
                      )),
                )),
          ])),
          const SizedBox(height: 9),
          Text(book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontFamily: 'serif',
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          const SizedBox(height: 3),
          Text(book.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Brand.muted, fontSize: 10)),
          const SizedBox(height: 6),
          Row(children: [
            const Icon(Icons.star_rounded, size: 14, color: Brand.accent),
            const SizedBox(width: 3),
            Text(book.rating.toStringAsFixed(1),
                style: const TextStyle(fontSize: 10)),
            const Spacer(),
            Text(_money(book.price),
                style: const TextStyle(
                    color: Brand.text,
                    fontSize: 10,
                    fontWeight: FontWeight.w700))
          ]),
        ]),
      );
  Future<void> _wishlist(BuildContext context) async {
    try {
      if (!store.isSignedIn) {
        await _askLogin(context, store);
        if (!store.isSignedIn) return;
      }
      await store.toggleWishlist(book);
    } catch (e) {
      _toast(context, '$e');
    }
  }
}

class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.book});
  final Book book;
  @override
  Widget build(BuildContext context) => Container(
      color: Brand.darkSurface,
      child: book.coverUrl.isEmpty
          ? _fallback()
          : Image.network(book.coverUrl,
              fit: BoxFit.cover, errorBuilder: (_, __, ___) => _fallback()));
  Widget _fallback() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.auto_stories_rounded, size: 30, color: Brand.accent),
        const SizedBox(height: 7),
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(book.title,
                maxLines: 3,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Brand.darkText)))
      ]));
}

class BookDetailPage extends StatefulWidget {
  const BookDetailPage({super.key, required this.store, required this.book});
  final StoreController store;
  final Book book;
  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  late Book book = widget.book;
  List<Review> reviews = [];
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final values = await Future.wait([
        widget.store.api.book(book.id),
        widget.store.api.reviews(book.id, widget.store.user?['_id']?.toString())
      ]);
      book = Book.fromJson(
          ((values[0] as Map)['book'] as Map).cast<String, dynamic>());
      reviews = values[1] as List<Review>;
    } catch (e) {
      error = '$e';
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Book details'), actions: [
          AnimatedBuilder(
              animation: widget.store,
              builder: (_, __) => IconButton(
                    onPressed: _favorite,
                    icon: Icon(
                        widget.store.wishlistIds.contains(book.id)
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: Brand.accent),
                  )),
        ]),
        body: loading
            ? const Center(
                child: CircularProgressIndicator(color: Brand.accent))
            : error != null
                ? Center(
                    child: Text(error!,
                        style: const TextStyle(color: Brand.muted)))
                : LayoutBuilder(builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 760;
                    final coverWidth =
                        constraints.maxWidth >= 1000 ? 300.0 : 245.0;
                    final coverHeight = coverWidth * 1.42;
                    return ListView(
                      padding: EdgeInsets.fromLTRB(
                          wide ? 34 : 19, 20, wide ? 34 : 19, 32),
                      children: [
                        Center(
                            child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1040),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (wide)
                                  Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        SizedBox(
                                            width: coverWidth,
                                            height: coverHeight,
                                            child: BookCover(book: book)),
                                        const SizedBox(width: 30),
                                        Expanded(
                                            child: _productSummary(context,
                                                centered: false)),
                                      ])
                                else ...[
                                  Center(
                                      child: SizedBox(
                                          width: 188,
                                          height: 266,
                                          child: BookCover(book: book))),
                                  const SizedBox(height: 18),
                                  _productSummary(context, centered: true),
                                ],
                                const SizedBox(height: 28),
                                Row(children: [
                                  const Expanded(
                                      child: SectionHeading(
                                          title: 'Reader reviews')),
                                  if (widget.store.isSignedIn)
                                    TextButton.icon(
                                        onPressed: _reviewDialog,
                                        icon: const Icon(
                                            Icons.rate_review_outlined,
                                            size: 17),
                                        label: const Text('Write one')),
                                ]),
                                if (reviews.isEmpty)
                                  const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 13),
                                      child: Text(
                                          'No reviews yet. Be the first to share your thoughts.',
                                          style: TextStyle(
                                              color: Brand.muted,
                                              fontSize: 11)))
                                else
                                  ...reviews.map(_reviewTile),
                                const SizedBox(height: 20),
                                const SectionHeading(
                                    title: 'More you may enjoy'),
                                const SizedBox(height: 10),
                                SizedBox(
                                    height: 255,
                                    child: ListView(
                                      scrollDirection: Axis.horizontal,
                                      children: widget.store.books
                                          .where((other) =>
                                              other.id != book.id &&
                                              (other.category ==
                                                      book.category ||
                                                  other.author == book.author))
                                          .take(7)
                                          .map((other) => SizedBox(
                                              width: 145,
                                              child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          right: 16),
                                                  child: BookCard(
                                                      store: widget.store,
                                                      book: other))))
                                          .toList(),
                                    )),
                              ]),
                        )),
                      ],
                    );
                  }),
      );

  Widget _productSummary(BuildContext context, {required bool centered}) {
    final alignment =
        centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.left;
    return Column(crossAxisAlignment: alignment, children: [
      Text(book.category.toUpperCase(),
          textAlign: textAlign,
          style: const TextStyle(
              color: Brand.accent,
              fontSize: 10,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 7),
      Text(book.title,
          textAlign: textAlign,
          style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 27,
              height: 1.16,
              fontWeight: FontWeight.w500)),
      const SizedBox(height: 5),
      Text('by ${book.author}',
          textAlign: textAlign,
          style: const TextStyle(color: Brand.muted, fontSize: 13)),
      const SizedBox(height: 11),
      Row(
          mainAxisAlignment:
              centered ? MainAxisAlignment.center : MainAxisAlignment.start,
          children: [
            const Icon(Icons.star_rounded, size: 17, color: Brand.accent),
            const SizedBox(width: 4),
            Text(
                '${book.rating.toStringAsFixed(1)}  ·  ${reviews.length} reviews',
                style: const TextStyle(fontSize: 11, color: Brand.muted)),
          ]),
      if (book.publisher.isNotEmpty ||
          book.isbn.isNotEmpty ||
          book.releaseDate.isNotEmpty) ...[
        const SizedBox(height: 12),
        Wrap(
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            spacing: 8,
            runSpacing: 6,
            children: [
              if (book.publisher.isNotEmpty)
                _metaChip(Icons.business_rounded, book.publisher),
              if (book.isbn.isNotEmpty)
                _metaChip(Icons.numbers_rounded, 'ISBN ${book.isbn}'),
              if (book.releaseDate.isNotEmpty)
                _metaChip(Icons.event_outlined, _date(book.releaseDate)),
            ]),
      ],
      const SizedBox(height: 17),
      Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              color: Brand.surface, borderRadius: BorderRadius.circular(4)),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(_money(book.price),
                style: const TextStyle(
                    color: Brand.text,
                    fontFamily: 'serif',
                    fontSize: 21,
                    fontWeight: FontWeight.w500)),
            Text(
                book.stock > 0
                    ? '${book.stock} in stock'
                    : 'Currently out of stock',
                style: TextStyle(
                    fontSize: 11,
                    color: book.stock > 0 ? Brand.muted : Brand.red)),
          ])),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(
            child: OutlinedButton.icon(
                onPressed: book.stock == 0 ? null : () => _addCart(),
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Add to cart'))),
        const SizedBox(width: 10),
        Expanded(
            child: ElevatedButton(
                onPressed:
                    book.stock == 0 ? null : () => _addCart(goCart: true),
                child: const Text('Buy with COD'))),
      ]),
      const SizedBox(height: 20),
      const SectionHeading(title: 'About this book'),
      const SizedBox(height: 8),
      Text(book.description,
          style:
              const TextStyle(color: Brand.muted, fontSize: 12, height: 1.7)),
    ]);
  }

  Widget _metaChip(IconData icon, String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
          color: Brand.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Brand.border)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Brand.accent),
        const SizedBox(width: 5),
        Flexible(
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Brand.muted, fontSize: 10))),
      ]));

  Future<void> _favorite() async {
    try {
      if (!widget.store.isSignedIn) {
        await _askLogin(context, widget.store);
        if (!widget.store.isSignedIn) return;
      }
      await widget.store.toggleWishlist(book);
    } catch (e) {
      _toast(context, '$e');
    }
  }

  Future<void> _addCart({bool goCart = false}) async {
    try {
      if (!widget.store.isSignedIn) {
        await _askLogin(context, widget.store);
        if (!widget.store.isSignedIn) return;
      }
      await widget.store.addToCart(book);
      if (goCart && mounted) {
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => CheckoutPage(store: widget.store)));
      } else if (mounted) _toast(context, 'Added to your bag.');
    } catch (e) {
      _toast(context, '$e');
    }
  }

  Widget _reviewTile(Review review) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
          color: Brand.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Brand.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(review.userName,
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700))),
          Text('★ ${review.rating}',
              style: const TextStyle(color: Brand.accent, fontSize: 11))
        ]),
        const SizedBox(height: 7),
        Text(review.body,
            style:
                const TextStyle(color: Brand.muted, fontSize: 11, height: 1.5)),
        Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
                onPressed: () async {
                  if (!widget.store.isSignedIn) {
                    await _askLogin(context, widget.store);
                    if (!widget.store.isSignedIn) return;
                  }
                  try {
                    await widget.store.api.likeReview(review.id);
                    await _load();
                  } catch (e) {
                    _toast(context, '$e');
                  }
                },
                icon: Icon(
                    review.liked
                        ? Icons.thumb_up_alt_rounded
                        : Icons.thumb_up_alt_outlined,
                    size: 15),
                label: Text('${review.likes} helpful')))
      ]));
  Future<void> _reviewDialog() async {
    var rating = 5;
    final text = TextEditingController();
    final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => StatefulBuilder(
            builder: (context, setDialog) => AlertDialog(
                    backgroundColor: Brand.surface,
                    title: const Text('Write a review'),
                    content: Column(mainAxisSize: MainAxisSize.min, children: [
                      DropdownButtonFormField<int>(
                          value: rating,
                          decoration:
                              const InputDecoration(labelText: 'Your rating'),
                          items: [1, 2, 3, 4, 5]
                              .map((value) => DropdownMenuItem(
                                  value: value, child: Text('$value stars')))
                              .toList(),
                          onChanged: (value) =>
                              setDialog(() => rating = value ?? 5)),
                      const SizedBox(height: 12),
                      TextField(
                          controller: text,
                          minLines: 3,
                          maxLines: 5,
                          maxLength: 2000,
                          decoration:
                              const InputDecoration(labelText: 'Your review'))
                    ]),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel')),
                      ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Submit'))
                    ])));
    if (result == true) {
      try {
        await widget.store.api.addReview(book.id, rating, text.text.trim());
        await _load();
      } catch (e) {
        _toast(context, '$e');
      }
    }
    text.dispose();
  }
}

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key, required this.store});
  final StoreController store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                const Text('YOUR SAVED SHELF',
                    style: TextStyle(
                        color: Brand.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4)),
                const SizedBox(height: 5),
                const Text('Wishlist',
                    style:
                        TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Keep the books you want close by.',
                    style: TextStyle(color: Brand.muted, fontSize: 12)),
                const SizedBox(height: 17),
                if (!store.isSignedIn)
                  SignedOutCard(onSignIn: () => _askLogin(context, store))
                else if (store.savedBooks.isEmpty)
                  const EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Your wishlist is waiting',
                      detail: 'Tap the heart on a book to save it here.')
                else
                  ...store.savedBooks
                      .map((book) => _WishRow(store: store, book: book))
              ]));
}

class _WishRow extends StatelessWidget {
  const _WishRow({required this.store, required this.book});
  final StoreController store;
  final Book book;
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: Brand.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Brand.border)),
      child: Row(children: [
        SizedBox(
            width: 58,
            height: 76,
            child: ClipRRect(
                borderRadius: BorderRadius.circular(7),
                child: BookCover(book: book))),
        const SizedBox(width: 11),
        Expanded(
            child: GestureDetector(
                onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            BookDetailPage(store: store, book: book))),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(book.author,
                          style: const TextStyle(
                              color: Brand.muted, fontSize: 10)),
                      const SizedBox(height: 7),
                      Text(_money(book.price),
                          style: const TextStyle(
                              color: Brand.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800))
                    ]))),
        IconButton(
            tooltip: 'Remove from wishlist',
            onPressed: () => store.toggleWishlist(book),
            icon: const Icon(Icons.favorite_rounded, color: Brand.accent)),
        IconButton(
            tooltip: 'Add to cart',
            onPressed: book.stock == 0
                ? null
                : () async {
                    try {
                      await store.addToCart(book);
                      _toast(context, 'Added to your bag.');
                    } catch (e) {
                      _toast(context, '$e');
                    }
                  },
            icon: const Icon(Icons.add_shopping_cart_rounded))
      ]));
}

class CartPage extends StatelessWidget {
  const CartPage({super.key, required this.store});
  final StoreController store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                const Text('READY WHEN YOU ARE',
                    style: TextStyle(
                        color: Brand.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4)),
                const SizedBox(height: 5),
                const Text('Your bag',
                    style:
                        TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                const Text('Payment is collected at your door.',
                    style: TextStyle(color: Brand.muted, fontSize: 12)),
                const SizedBox(height: 17),
                if (!store.isSignedIn)
                  SignedOutCard(onSignIn: () => _askLogin(context, store))
                else if (store.cartItems.isEmpty)
                  EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Your bag is empty',
                      detail: 'Find a book and it will be waiting here.')
                else
                  ...store.cartItems
                      .map((line) => _CartRow(store: store, line: line)),
                if (store.isSignedIn && store.cartItems.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: Brand.surface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Brand.border)),
                      child: Column(children: [
                        PriceRow(
                            label: 'Subtotal', value: _money(store.cartTotal)),
                        const SizedBox(height: 8),
                        const PriceRow(label: 'Delivery', value: 'Included'),
                        const Divider(height: 20),
                        PriceRow(
                            label: 'Total',
                            value: _money(store.cartTotal),
                            strong: true),
                        const SizedBox(height: 13),
                        const Row(children: [
                          Icon(Icons.payments_outlined,
                              size: 17, color: Brand.accent),
                          SizedBox(width: 8),
                          Text('Cash on Delivery',
                              style:
                                  TextStyle(fontSize: 11, color: Brand.muted))
                        ]),
                        const SizedBox(height: 13),
                        SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                                onPressed: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            CheckoutPage(store: store))),
                                icon: const Icon(Icons.lock_outline_rounded,
                                    size: 18),
                                label: const Text('Continue to checkout')))
                      ]))
                ]
              ]));
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.store, required this.line});
  final StoreController store;
  final CartLine line;
  @override
  Widget build(BuildContext context) {
    final cover = SizedBox(
        width: 58,
        height: 76,
        child: ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: BookCover(book: line.book)));
    final info = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(line.book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 4),
          Text(line.book.author,
              style: const TextStyle(color: Brand.muted, fontSize: 10)),
          const SizedBox(height: 7),
          Text(_money(line.lineTotal),
              style: const TextStyle(
                  color: Brand.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800))
        ]);
    final quantityControls = Row(mainAxisSize: MainAxisSize.min, children: [
      IconButton(
          onPressed: line.quantity <= 1
              ? null
              : () => _run(context,
                  () => store.changeQuantity(line, line.quantity - 1)),
          icon: const Icon(Icons.remove_circle_outline_rounded, size: 19)),
      Text('${line.quantity}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
      IconButton(
          onPressed: () => _run(
              context, () => store.changeQuantity(line, line.quantity + 1)),
          icon: const Icon(Icons.add_circle_outline_rounded, size: 19)),
    ]);
    final removeButton = IconButton(
        tooltip: 'Remove',
        onPressed: () => _run(context, () => store.removeFromCart(line)),
        icon: const Icon(Icons.delete_outline_rounded,
            size: 19, color: Brand.muted));
    return Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
            color: Brand.surface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Brand.border)),
        child: LayoutBuilder(builder: (context, constraints) {
          if (constraints.maxWidth < 340) {
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                cover,
                const SizedBox(width: 11),
                Expanded(child: info),
                removeButton,
              ]),
              const SizedBox(height: 4),
              quantityControls,
            ]);
          }
          return Row(children: [
            cover,
            const SizedBox(width: 11),
            Expanded(child: info),
            ...quantityControls.children,
            removeButton,
          ]);
        }));
  }
  Future<void> _run(
      BuildContext context, Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      _toast(context, '$e');
    }
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.store});
  final StoreController store;
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  List<Address> addresses = [];
  String? selected;
  bool loading = true, sending = false;
  String? error;
  // One stable key per checkout screen so a retry cannot create a second order.
  final idempotencyKey =
      'cob-${DateTime.now().microsecondsSinceEpoch}-${math.Random().nextInt(1 << 30)}';
  @override
  void initState() {
    super.initState();
    widget.store.api.addresses().then((value) {
      if (mounted)
        setState(() {
          addresses = value;
          selected = value.isEmpty
              ? null
              : (value.where((a) => a.isDefault).isEmpty
                  ? value.first.id
                  : value.firstWhere((a) => a.isDefault).id);
          loading = false;
        });
    }).catchError((e) {
      if (mounted)
        setState(() {
          error = '$e';
          loading = false;
        });
    });
  }

  Future<void> _addAddress() async {
    final address = await Navigator.push<Address>(
        context, MaterialPageRoute(builder: (_) => const AddressFormPage()));
    if (address != null) {
      try {
        await widget.store.addAddress(address);
        if (mounted)
          setState(() {
            addresses = widget.store.savedAddresses;
            selected = addresses.last.id;
          });
      } catch (e) {
        if (mounted) _toast(context, '$e');
      }
    }
  }

  Future<void> _placeOrder() async {
    if (selected == null) return;
    setState(() {
      sending = true;
      error = null;
    });
    try {
      final order = await widget.store.checkout(
          addresses.firstWhere((a) => a.id == selected),
          idempotencyKey: idempotencyKey);
      await widget.store.refreshCart();
      if (mounted)
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    OrderConfirmationPage(store: widget.store, order: order)));
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Brand.accent))
          : ListView(padding: const EdgeInsets.all(18), children: [
              const SectionHeading(title: 'Delivery address'),
              const SizedBox(height: 10),
              if (addresses.isEmpty)
                Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                        color: Brand.surface,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Brand.border)),
                    child: const Text(
                        'Add a delivery address before placing your order.',
                        style: TextStyle(color: Brand.muted, fontSize: 12)))
              else
                ...addresses.map((address) => RadioListTile<String>(
                    value: address.id,
                    groupValue: selected,
                    onChanged: (value) => setState(() => selected = value),
                    activeColor: Brand.accent,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    tileColor: Brand.surface,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                        side: const BorderSide(color: Brand.border)),
                    title: Text(address.recipient,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 12)),
                    subtitle: Text('${address.formatted}\n${address.phone}',
                        style: const TextStyle(
                            color: Brand.muted, fontSize: 10)))),
              const SizedBox(height: 9),
              OutlinedButton.icon(
                  onPressed: _addAddress,
                  icon: const Icon(Icons.add),
                  label: const Text('Add a delivery address')),
              const SizedBox(height: 23),
              const SectionHeading(title: 'Order summary'),
              const SizedBox(height: 8),
              ...widget.store.cartItems.map((line) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: PriceRow(
                      label: '${line.book.title}  × ${line.quantity}',
                      value: _money(line.lineTotal)))),
              const Divider(height: 22),
              PriceRow(
                  label: 'Total due on delivery',
                  value: _money(widget.store.cartTotal),
                  strong: true),
              const SizedBox(height: 17),
              Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: Brand.surface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Brand.border)),
                  child: const Row(children: [
                    Icon(Icons.payments_outlined, color: Brand.accent),
                    SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text('Cash on Delivery',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, fontSize: 12)),
                          SizedBox(height: 3),
                          Text(
                              'Pay the delivery person when your books arrive.',
                              style:
                                  TextStyle(color: Brand.muted, fontSize: 10))
                        ]))
                  ])),
              if (error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(error!,
                        style:
                            const TextStyle(color: Brand.red, fontSize: 11))),
              const SizedBox(height: 18),
              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed:
                          selected == null || sending ? null : _placeOrder,
                      child:
                          Text(sending ? 'Placing order…' : 'Place COD order')))
            ]));
}

class OrderConfirmationPage extends StatelessWidget {
  const OrderConfirmationPage(
      {super.key, required this.store, required this.order});
  final StoreController store;
  final StoreOrder order;
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Order confirmed')),
      body: ListView(padding: const EdgeInsets.all(22), children: [
        const SizedBox(height: 18),
        Center(
            child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                    color: Brand.green.withOpacity(.14),
                    borderRadius: BorderRadius.circular(4)),
                child: const Icon(Icons.check_rounded,
                    size: 42, color: Brand.green))),
        const SizedBox(height: 18),
        const Text('Your next chapter is on its way.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text(
            'Your order has been placed. Payment is due when it arrives.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Brand.muted, fontSize: 12, height: 1.5)),
        const SizedBox(height: 25),
        Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Brand.surface,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Brand.border)),
            child: Column(children: [
              PriceRow(label: 'Order number', value: order.orderNumber),
              const SizedBox(height: 12),
              PriceRow(label: 'Payment', value: 'Cash on Delivery'),
              const SizedBox(height: 12),
              PriceRow(
                  label: 'Total', value: _money(order.total), strong: true),
              const Divider(height: 23),
              Text(order.address.formatted,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Brand.muted, fontSize: 11))
            ])),
        const SizedBox(height: 15),
        ElevatedButton(
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
            },
            child: const Text('Continue browsing')),
        TextButton(
            onPressed: () {
              Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MyOrdersPage(store: store)));
            },
            child: const Text('View my orders'))
      ]));
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.store});
  final StoreController store;
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: store,
      builder: (context, _) => ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
              children: [
                const Text('YOUR CHESTOFBOOKS',
                    style: TextStyle(
                        color: Brand.accent,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4)),
                const SizedBox(height: 5),
                const Text('Profile',
                    style:
                        TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                const SizedBox(height: 17),
                if (!store.isSignedIn)
                  SignedOutCard(onSignIn: () => _askLogin(context, store))
                else
                  Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                          color: Brand.surface,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Brand.border)),
                      child: Row(children: [
                        CircleAvatar(
                            backgroundColor: Brand.surface,
                            child: Text(_initial(store.user?['name']),
                                style: const TextStyle(color: Brand.accent))),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('${store.user?['name'] ?? ''}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                              const SizedBox(height: 3),
                              Text('${store.user?['email'] ?? ''}',
                                  style: const TextStyle(
                                      color: Brand.muted, fontSize: 10))
                            ])),
                        IconButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        EditProfilePage(store: store))),
                            icon: const Icon(Icons.edit_outlined, size: 19))
                      ])),
                const SizedBox(height: 17),
                const SectionHeading(title: 'Account'),
                const SizedBox(height: 7),
                if (store.isSignedIn) ...[
                  _ProfileTile(
                      icon: Icons.receipt_long_outlined,
                      title: 'Orders & tracking',
                      subtitle: 'Follow status updates from the store',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => MyOrdersPage(store: store)))),
                  _ProfileTile(
                      icon: Icons.location_on_outlined,
                      title: 'Shipping addresses',
                      subtitle: 'Manage delivery details',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AddressBookPage(store: store)))),
                  _ProfileTile(
                      icon: Icons.payments_outlined,
                      title: 'Payment method',
                      subtitle: 'Cash on Delivery',
                      trailing: 'COD',
                      onTap: () => _info(context, 'Cash on Delivery',
                          'Payment is collected by the delivery person when your order arrives. No card details are collected or stored.'))
                ],
                _ProfileTile(
                    icon: Icons.tune_rounded,
                    title: 'Preferences',
                    subtitle: 'Warm paper & charcoal palette',
                    onTap: () => _info(context, 'Preferences',
                        'ChestOfBooks uses a warm paper palette with charcoal details.')),
                _ProfileTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Help & FAQ',
                    subtitle: 'Answers to common questions',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const HelpPage()))),
                _ProfileTile(
                    icon: Icons.info_outline_rounded,
                    title: 'About ChestOfBooks',
                    subtitle: 'A thoughtful place for readers',
                    onTap: () => _info(context, 'About ChestOfBooks',
                        'ChestOfBooks is a curated bookstore project. Browse a curated catalog, save favorites, and place Cash on Delivery orders.')),
                if (store.isSignedIn)
                  Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await store.signOut();
                            } catch (e) {
                              _toast(context, '$e');
                            }
                          },
                          icon: const Icon(Icons.logout_rounded),
                          label: const Text('Sign out')))
              ]));
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.onTap,
      this.trailing});
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final String? trailing;
  @override
  Widget build(BuildContext context) => Card(
      color: Brand.surface,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: Brand.border)),
      child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: Brand.accent),
          title: Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          subtitle: Text(subtitle,
              style: const TextStyle(color: Brand.muted, fontSize: 10)),
          trailing: trailing == null
              ? const Icon(Icons.chevron_right_rounded, color: Brand.muted)
              : Text(trailing!,
                  style: const TextStyle(
                      color: Brand.accent,
                      fontWeight: FontWeight.w800,
                      fontSize: 10))));
}

class MyOrdersPage extends StatefulWidget {
  const MyOrdersPage({super.key, required this.store});
  final StoreController store;
  @override
  State<MyOrdersPage> createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage> {
  bool loading = true;
  String? error;
  @override
  void initState() {
    super.initState();
    widget.store.refreshOrders().then((_) {
      if (mounted) setState(() => loading = false);
    }).catchError((e) {
      if (mounted)
        setState(() {
          error = '$e';
          loading = false;
        });
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Orders & tracking')),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Brand.accent))
          : error != null
              ? Center(
                  child:
                      Text(error!, style: const TextStyle(color: Brand.muted)))
              : widget.store.customerOrders.isEmpty
                  ? const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No orders yet',
                      detail: 'Completed checkouts will show up here.')
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: widget.store.customerOrders
                          .map((order) => _OrderCard(order: order))
                          .toList()));
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final StoreOrder order;
  @override
  Widget build(BuildContext context) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Brand.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Brand.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Text(order.orderNumber,
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 12))),
          _StatusPill(status: order.status)
        ]),
        const SizedBox(height: 5),
        Text(_date(order.createdAt),
            style: const TextStyle(color: Brand.muted, fontSize: 10)),
        const Divider(height: 20),
        ...order.items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: PriceRow(
                label: '${item['title']} × ${item['quantity']}',
                value: _money((item['lineTotal'] as num?)?.round() ?? 0)))),
        const Divider(height: 15),
        PriceRow(
            label: 'Total · COD', value: _money(order.total), strong: true),
        const SizedBox(height: 13),
        const Text('DELIVERY PROGRESS',
            style: TextStyle(
                color: Brand.muted,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .8)),
        const SizedBox(height: 8),
        ...order.statusHistory.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(children: [
              const Icon(Icons.circle, size: 7, color: Brand.accent),
              const SizedBox(width: 8),
              Expanded(
                  child: Text('${entry['status']}',
                      style: const TextStyle(fontSize: 10))),
              Text(_date('${entry['at']}'),
                  style: const TextStyle(color: Brand.muted, fontSize: 9))
            ])))
      ]));
}

class AddressBookPage extends StatefulWidget {
  const AddressBookPage({super.key, required this.store});
  final StoreController store;
  @override
  State<AddressBookPage> createState() => _AddressBookPageState();
}

class _AddressBookPageState extends State<AddressBookPage> {
  bool loading = true;
  @override
  void initState() {
    super.initState();
    widget.store.refreshAddresses().then((_) {
      if (mounted) setState(() => loading = false);
    });
  }

  Future<void> _edit([Address? existing]) async {
    final address = await Navigator.push<Address>(context,
        MaterialPageRoute(builder: (_) => AddressFormPage(existing: existing)));
    if (address != null) {
      try {
        if (address.id.isEmpty) {
          await widget.store.addAddress(address);
        } else {
          await widget.store.updateAddress(address);
        }
        if (mounted) setState(() {});
      } catch (e) {
        if (mounted) _toast(context, '$e');
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: const Text('Shipping addresses'),
          actions: [IconButton(onPressed: _edit, icon: const Icon(Icons.add))]),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Brand.accent))
          : ListView(padding: const EdgeInsets.all(16), children: [
              ...widget.store.savedAddresses.map((address) => Card(
                  color: Brand.surface,
                  child: ListTile(
                      onTap: () => _edit(address),
                      leading: const Icon(Icons.location_on_outlined,
                          color: Brand.accent),
                      title: Text(address.recipient),
                      subtitle: Text('${address.formatted}\n${address.phone}'),
                      isThreeLine: true,
                      trailing: IconButton(
                          onPressed: () async {
                            try {
                              await widget.store.deleteAddress(address);
                              if (mounted) setState(() {});
                            } catch (e) {
                              if (mounted) _toast(context, '$e');
                            }
                          },
                          icon: const Icon(Icons.delete_outline_rounded,
                              color: Brand.muted))))),
              OutlinedButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.add),
                  label: const Text('Add address'))
            ]));
}

class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.existing});
  final Address? existing;
  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final formKey = GlobalKey<FormState>();
  final fields = List.generate(7, (_) => TextEditingController());
  bool makeDefault = false;
  final labels = const [
    'Recipient name',
    'Phone number',
    'Street address',
    'Apartment / area (optional)',
    'City',
    'Region / province',
    'Postal code'
  ];
  @override
  void initState() {
    super.initState();
    final address = widget.existing;
    if (address != null) {
      fields[0].text = address.recipient;
      fields[1].text = address.phone;
      fields[2].text = address.line1;
      fields[3].text = address.line2;
      fields[4].text = address.city;
      fields[5].text = address.region;
      fields[6].text = address.postalCode;
      makeDefault = address.isDefault;
    }
  }

  @override
  void dispose() {
    for (final field in fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
          title: Text(
              widget.existing == null ? 'Delivery address' : 'Edit address')),
      body: Form(
          key: formKey,
          child: ListView(padding: const EdgeInsets.all(18), children: [
            ...List.generate(
              fields.length,
              (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                      controller: fields[index],
                      textCapitalization: index == 1
                          ? TextCapitalization.none
                          : TextCapitalization.words,
                      keyboardType: index == 1
                          ? TextInputType.phone
                          : TextInputType.streetAddress,
                      decoration: InputDecoration(labelText: labels[index]),
                      validator: (value) =>
                          index == 3 || (value?.trim().isNotEmpty ?? false)
                              ? null
                              : 'Please fill this field.')),
            ),
            CheckboxListTile(
                value: makeDefault,
                onChanged: (value) =>
                    setState(() => makeDefault = value ?? false),
                title: const Text('Make this my default address',
                    style: TextStyle(fontSize: 12)),
                activeColor: Brand.accent,
                contentPadding: EdgeInsets.zero),
            const SizedBox(height: 9),
            ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.pop(
                      context,
                      Address(
                          id: widget.existing?.id ?? '',
                          recipient: fields[0].text.trim(),
                          phone: fields[1].text.trim(),
                          line1: fields[2].text.trim(),
                          line2: fields[3].text.trim(),
                          city: fields[4].text.trim(),
                          region: fields[5].text.trim(),
                          postalCode: fields[6].text.trim(),
                          country: widget.existing?.country ?? 'Pakistan',
                          isDefault: makeDefault));
                },
                child: Text(widget.existing == null
                    ? 'Save address'
                    : 'Update address'))
          ])));
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key, required this.store});
  final StoreController store;
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final formKey = GlobalKey<FormState>();
  late final name =
      TextEditingController(text: '${widget.store.user?['name'] ?? ''}');
  late final email =
      TextEditingController(text: '${widget.store.user?['email'] ?? ''}');
  bool busy = false;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: Form(
          key: formKey,
          child: ListView(padding: const EdgeInsets.all(18), children: [
            TextFormField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) =>
                    (v?.trim().length ?? 0) < 2 ? 'Enter your name.' : null),
            const SizedBox(height: 13),
            TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v?.contains('@') ?? false)
                    ? null
                    : 'Enter a valid email.'),
            const SizedBox(height: 18),
            ElevatedButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setState(() => busy = true);
                        try {
                          await widget.store.updateProfile(
                              name.text.trim(), email.text.trim());
                          if (mounted) Navigator.pop(context);
                        } catch (e) {
                          if (mounted) _toast(context, '$e');
                        } finally {
                          if (mounted) setState(() => busy = false);
                        }
                      },
                child: Text(busy ? 'Saving…' : 'Save changes'))
          ])));
}

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: ListView(padding: const EdgeInsets.all(14), children: const [
        ExpansionTile(title: Text('How do I pay for an order?'), children: [
          Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                  'Payment is Cash on Delivery. Pay the delivery person when your books arrive.',
                  style: TextStyle(color: Brand.muted)))
        ]),
        ExpansionTile(title: Text('How can I follow my order?'), children: [
          Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                  'Open Profile → Orders & tracking to see status updates posted by the store team.',
                  style: TextStyle(color: Brand.muted)))
        ]),
        ExpansionTile(title: Text('Can I change my order status?'), children: [
          Padding(
              padding: EdgeInsets.all(14),
              child: Text(
                  'Only the store administrator updates order progress. The app does not provide live GPS tracking.',
                  style: TextStyle(color: Brand.muted)))
        ]),
        ExpansionTile(
            title: Text('How do I save a book for later?'),
            children: [
              Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                      'Tap the heart on a book. Sign in first to keep your wishlist synced to your account.',
                      style: TextStyle(color: Brand.muted)))
            ]),
        ExpansionTile(
            title: Text('Do you store payment card details?'),
            children: [
              Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                      'No. The store currently supports Cash on Delivery only and does not request card details.',
                      style: TextStyle(color: Brand.muted)))
            ])
      ]));
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.store});
  final StoreController store;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController(),
      email = TextEditingController(),
      password = TextEditingController();
  bool registering = false, busy = false;
  String? error;
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!formKey.currentState!.validate()) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (registering) {
        await widget.store
            .register(name.text.trim(), email.text.trim(), password.text);
      } else {
        await widget.store.signIn(email.text.trim(), password.text);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(),
      body: ListView(
          padding: const EdgeInsets.fromLTRB(22, 5, 22, 30),
          children: [
            Center(
                child: Container(
                    width: 59,
                    height: 59,
                    decoration: BoxDecoration(
                        color: Brand.accent,
                        borderRadius: BorderRadius.circular(4)),
                    child: const Icon(Icons.menu_book_rounded,
                        color: Brand.background, size: 31))),
            const SizedBox(height: 17),
            Text(registering ? 'Join the reading room.' : 'Welcome back.',
                textAlign: TextAlign.center,
                style:
                    const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
                registering
                    ? 'Create an account to keep your books in one place.'
                    : 'Sign in to access your wishlist and orders.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Brand.muted, fontSize: 11)),
            if (error != null)
              Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(error!,
                      style: const TextStyle(color: Brand.red, fontSize: 11))),
            const SizedBox(height: 20),
            Form(
                key: formKey,
                child: Column(children: [
                  if (registering)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 11),
                        child: TextFormField(
                            controller: name,
                            textCapitalization: TextCapitalization.words,
                            decoration:
                                const InputDecoration(labelText: 'Full name'),
                            validator: (v) => (v?.trim().length ?? 0) < 2
                                ? 'Enter your name.'
                                : null)),
                  TextFormField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration:
                          const InputDecoration(labelText: 'Email address'),
                      validator: (v) => (v?.contains('@') ?? false)
                          ? null
                          : 'Enter a valid email.'),
                  const SizedBox(height: 11),
                  TextFormField(
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                      validator: (v) => (v?.length ?? 0) < 8
                          ? 'Use at least 8 characters.'
                          : null),
                  if (!registering)
                    Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                            onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => ForgotPasswordPage(
                                        store: widget.store))),
                            child: const Text('Forgot password?'))),
                  const SizedBox(height: 8),
                  SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: busy ? null : _submit,
                          child: Text(busy
                              ? 'Please wait…'
                              : registering
                                  ? 'Create account'
                                  : 'Sign in')))
                ])),
            const SizedBox(height: 13),
            TextButton(
                onPressed: () => setState(() {
                      registering = !registering;
                      error = null;
                    }),
                child: Text(registering
                    ? 'Already have an account? Sign in'
                    : 'New to ChestOfBooks? Create an account'))
          ]));
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key, required this.store});
  final StoreController store;
  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final email = TextEditingController(),
      token = TextEditingController(),
      password = TextEditingController();
  String? message, error;
  bool waiting = false, requested = false;
  Future<void> _request() async {
    setState(() => waiting = true);
    try {
      final data = await widget.store.api.request('/auth/forgot-password',
          method: 'POST', body: {'email': email.text.trim()});
      setState(() {
        message = '${data['message']}';
        requested = true;
        if (data['demoResetToken'] != null)
          token.text = '${data['demoResetToken']}';
      });
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      setState(() => waiting = false);
    }
  }

  Future<void> _reset() async {
    setState(() => waiting = true);
    try {
      final data = await widget.store.api.request('/auth/reset-password',
          method: 'POST',
          body: {'token': token.text.trim(), 'password': password.text});
      setState(() => message = '${data['message']}');
    } catch (e) {
      setState(() => error = '$e');
    } finally {
      setState(() => waiting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('Password help',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 7),
        const Text(
            'If email delivery is configured, a reset token will be sent. Local demo mode shows the token here.',
            style: TextStyle(color: Brand.muted, fontSize: 12)),
        const SizedBox(height: 18),
        TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email address')),
        const SizedBox(height: 12),
        ElevatedButton(
            onPressed: waiting ? _null : _request,
            child: Text(waiting ? 'Please wait…' : 'Request reset')),
        if (message != null)
          Padding(
              padding: const EdgeInsets.only(top: 13),
              child: Text(message!,
                  style: const TextStyle(color: Brand.accent, fontSize: 11))),
        if (requested) ...[
          const SizedBox(height: 18),
          TextField(
              controller: token,
              decoration: const InputDecoration(labelText: 'Reset token')),
          const SizedBox(height: 11),
          TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                  labelText: 'New password (8+ characters)')),
          const SizedBox(height: 12),
          ElevatedButton(
              onPressed: waiting ? _null : _reset,
              child: const Text('Set new password'))
        ],
        if (error != null)
          Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(error!,
                  style: const TextStyle(color: Brand.red, fontSize: 11)))
      ]));
  VoidCallback? get _null => null;
}

class SignedOutCard extends StatelessWidget {
  const SignedOutCard({super.key, required this.onSignIn});
  final Future<void> Function() onSignIn;
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Brand.surface,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Brand.border)),
      child: Column(children: [
        const Icon(Icons.person_outline_rounded, color: Brand.accent, size: 29),
        const SizedBox(height: 8),
        const Text('Sign in to keep things in sync',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 5),
        const Text(
            'Your cart, saved books, addresses, and orders stay with your account.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Brand.muted, fontSize: 10, height: 1.5)),
        const SizedBox(height: 13),
        ElevatedButton(
            onPressed: onSignIn, child: const Text('Sign in or create account'))
      ]));
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
      {super.key, required this.title, this.action, this.onTap});
  final String title;
  final String? action;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontFamily: 'serif',
                    fontSize: 18,
                    fontWeight: FontWeight.w500))),
        if (action != null)
          TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(
                  foregroundColor: Brand.accent,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(40, 30)),
              child: Text(action!,
                  style: const TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600)))
      ]);
}

class PriceRow extends StatelessWidget {
  const PriceRow(
      {super.key,
      required this.label,
      required this.value,
      this.strong = false});
  final String label, value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
            child: Text(label,
                style: TextStyle(
                    color: strong ? Brand.text : Brand.muted,
                    fontSize: strong ? 12 : 10,
                    fontWeight: strong ? FontWeight.w800 : FontWeight.w400))),
        Text(value,
            style: TextStyle(
                color: strong ? Brand.accent : Brand.text,
                fontSize: strong ? 14 : 10,
                fontWeight: strong ? FontWeight.w800 : FontWeight.w600))
      ]);
}

class EmptyState extends StatelessWidget {
  const EmptyState(
      {super.key,
      required this.icon,
      required this.title,
      required this.detail,
      this.action,
      this.onAction});
  final IconData icon;
  final String title, detail;
  final String? action;
  final FutureOr<void> Function()? onAction;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(children: [
        Icon(icon, color: Brand.accent, size: 36),
        const SizedBox(height: 10),
        Text(title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 5),
        Text(detail,
            textAlign: TextAlign.center,
            style:
                const TextStyle(color: Brand.muted, fontSize: 11, height: 1.5)),
        if (action != null)
          TextButton(onPressed: onAction, child: Text(action!))
      ]));
}

class SmallLoader extends StatelessWidget {
  const SmallLoader({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.all(20),
      child: Center(
          child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: Brand.accent))));
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      'Delivered' => Brand.green,
      'Cancelled' => Brand.red,
      'Shipped' || 'Out for Delivery' => Brand.green,
      _ => Brand.amber
    };
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
            color: color.withOpacity(.13),
            borderRadius: BorderRadius.circular(20)),
        child: Text(status,
            style: TextStyle(
                color: color, fontSize: 9, fontWeight: FontWeight.w700)));
  }
}

Future<void> _askLogin(BuildContext context, StoreController store) async {
  final result = await Navigator.push<bool>(
      context, MaterialPageRoute(builder: (_) => LoginPage(store: store)));
  if (result == true && context.mounted) _toast(context, 'You are signed in.');
}

String _initial(dynamic name) {
  final value = '$name'.trim();
  return value.isEmpty ? 'R' : value.substring(0, 1).toUpperCase();
}

void _toast(BuildContext context, String text) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      backgroundColor: Brand.surface));
}

void _info(BuildContext context, String title, String body) {
  showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
              backgroundColor: Brand.surface,
              title: Text(title),
              content: Text(body,
                  style: const TextStyle(color: Brand.muted, height: 1.5)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'))
              ]));
}

String _money(int amount) =>
    'Rs. ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')}';
String _date(String value) {
  final date = DateTime.tryParse(value);
  return date == null
      ? value
      : '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
}

String _month(int month) => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ][month - 1];
