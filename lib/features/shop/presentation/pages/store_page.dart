import 'package:flutter/material.dart';
import 'package:flutter_application_1/features/shop/data/models/vegetable_product.dart';
import 'package:flutter_application_1/features/shop/data/vegetable_catalog.dart';
import 'package:flutter_application_1/features/shop/presentation/widgets/vegetable_product_card.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  State<StorePage> createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final _searchController = TextEditingController();
  final Map<String, int> _cart = {};
  String _selectedCategory = 'All';
  String _searchQuery = '';

  static const _categories = ['All', 'Leafy', 'Cruciferous', 'Herbs'];

  List<VegetableProduct> get _visibleProducts {
    return vegetableCatalog.where((product) {
      final matchesCategory =
          _selectedCategory == 'All' || product.category == _selectedCategory;
      final query = _searchQuery.trim().toLowerCase();
      final matchesSearch =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  int get _cartCount => _cart.values.fold(0, (total, count) => total + count);

  double get _cartTotal {
    return vegetableCatalog.fold(
      0,
      (total, product) => total + product.price * (_cart[product.id] ?? 0),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth < 500
                    ? 18.0
                    : 28.0;
                final columnCount = constraints.maxWidth >= 1000
                    ? 5
                    : constraints.maxWidth >= 700
                    ? 4
                    : 2;
                final products = _visibleProducts;

                return CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          15,
                          horizontalPadding,
                          0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildTopBar(),
                            const SizedBox(height: 25),
                            const Text(
                              'Good food, good mood.',
                              style: TextStyle(
                                color: Color(0xFF20352A),
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                              ),
                            ),
                            const SizedBox(height: 5),
                            const Text(
                              'The freshest greens, picked for you.',
                              style: TextStyle(
                                color: Color(0xFF818B7F),
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildPromoBanner(),
                            const SizedBox(height: 20),
                            _buildSearchField(),
                            const SizedBox(height: 20),
                            _buildCategorySelector(),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Fresh today',
                                    style: TextStyle(
                                      color: Color(0xFF20352A),
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${products.length} products',
                                  style: const TextStyle(
                                    color: Color(0xFF8A9387),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    if (products.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 44),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.eco_outlined,
                                size: 42,
                                color: Color(0xFF9AAF98),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No greens found for "$_searchQuery"',
                                style: const TextStyle(
                                  color: Color(0xFF718071),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          horizontalPadding,
                          0,
                          horizontalPadding,
                          28,
                        ),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final product = products[index];
                            return VegetableProductCard(
                              product: product,
                              quantity: _cart[product.id] ?? 0,
                              onAdd: () => _addToCart(product),
                            );
                          }, childCount: products.length),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columnCount,
                                mainAxisExtent: 260,
                                crossAxisSpacing: 13,
                                mainAxisSpacing: 13,
                              ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: const Color(0xFFE7F2E3),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.eco_rounded,
            color: Color(0xFF2E7D32),
            size: 24,
          ),
        ),
        const SizedBox(width: 10),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'GREEN BASKET',
                style: TextStyle(
                  color: Color(0xFF24452D),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Your fresh market',
                style: TextStyle(color: Color(0xFF859083), fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'View basket',
          onPressed: _showCart,
          style: IconButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF315D38),
            fixedSize: const Size(44, 44),
          ),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.shopping_basket_outlined, size: 22),
              if (_cartCount > 0)
                Positioned(
                  top: -7,
                  right: -9,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 17,
                      minHeight: 17,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE87B43),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$_cartCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPromoBanner() {
    return Container(
      height: 148,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF397E42), Color(0xFF205B35)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -47,
            child: Container(
              width: 185,
              height: 185,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 1,
            child: const Text('🥦🥬', style: TextStyle(fontSize: 66)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 17, 18, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'FRESHNESS, DELIVERED',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Spacer(),
                const Text(
                  'Eat green,\nlive well.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Farm-fresh favorites, every day',
                  style: TextStyle(color: Color(0xFFDCEEDD), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search fresh vegetables...',
        hintStyle: const TextStyle(color: Color(0xFFA0A99F), fontSize: 13),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Color(0xFF839183),
          size: 21,
        ),
        suffixIcon: _searchQuery.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
                icon: const Icon(Icons.close_rounded, size: 19),
              ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE8ECE5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE8ECE5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFF70A875)),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _categories.map((category) {
          final selected = category == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(category),
              selected: selected,
              onSelected: (_) => setState(() => _selectedCategory = category),
              showCheckmark: false,
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF657263),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              selectedColor: const Color(0xFF2E7D32),
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected
                    ? const Color(0xFF2E7D32)
                    : const Color(0xFFE7ECE4),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _addToCart(VegetableProduct product) {
    setState(() {
      _cart.update(product.id, (quantity) => quantity + 1, ifAbsent: () => 1);
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${product.name} added to your basket'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
  }

  void _changeQuantity(String id, int change, StateSetter refreshSheet) {
    setState(() {
      final nextQuantity = (_cart[id] ?? 0) + change;
      if (nextQuantity <= 0) {
        _cart.remove(id);
      } else {
        _cart[id] = nextQuantity;
      }
    });
    refreshSheet(() {});
  }

  void _showCart() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, refreshSheet) {
            final cartProducts = vegetableCatalog
                .where((product) => (_cart[product.id] ?? 0) > 0)
                .toList();
            final listHeight = (cartProducts.length * 72.0).clamp(0.0, 260.0);

            return SafeArea(
              top: false,
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(24),
                    bottom: Radius.circular(24),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFDDE4DA),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 17),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Your basket',
                            style: TextStyle(
                              color: Color(0xFF20352A),
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          _cartCount == 1 ? '1 item' : '$_cartCount items',
                          style: const TextStyle(
                            color: Color(0xFF82907F),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (cartProducts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'Your basket is empty. Add some fresh greens!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF82907F)),
                        ),
                      )
                    else
                      SizedBox(
                        height: listHeight,
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: cartProducts.length,
                          separatorBuilder: (_, _) => const Divider(
                            height: 1,
                            color: Color(0xFFF0F2ED),
                          ),
                          itemBuilder: (context, index) {
                            final product = cartProducts[index];
                            final quantity = _cart[product.id] ?? 0;
                            return SizedBox(
                              height: 72,
                              child: Row(
                                children: [
                                  Text(
                                    product.emoji,
                                    style: const TextStyle(fontSize: 29),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product.name,
                                          style: const TextStyle(
                                            color: Color(0xFF293C2E),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '\$${(product.price * quantity).toStringAsFixed(2)}',
                                          style: const TextStyle(
                                            color: Color(0xFF718070),
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove one ${product.name}',
                                    onPressed: () => _changeQuantity(
                                      product.id,
                                      -1,
                                      refreshSheet,
                                    ),
                                    icon: const Icon(
                                      Icons.remove_circle_outline,
                                      size: 20,
                                    ),
                                  ),
                                  Text(
                                    '$quantity',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Add one ${product.name}',
                                    onPressed: () => _changeQuantity(
                                      product.id,
                                      1,
                                      refreshSheet,
                                    ),
                                    icon: const Icon(
                                      Icons.add_circle_outline,
                                      size: 20,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 13),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Total',
                            style: TextStyle(
                              color: Color(0xFF586858),
                              fontSize: 14,
                            ),
                          ),
                        ),
                        Text(
                          '\$${_cartTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Color(0xFF20352A),
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      height: 49,
                      child: FilledButton(
                        onPressed: cartProducts.isEmpty
                            ? null
                            : () {
                                Navigator.of(sheetContext).pop();
                                setState(_cart.clear);
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Thanks! Checkout is a demo feature.',
                                    ),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Continue to checkout',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
