import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/routes/app_pages.dart';
import 'package:node_mobile/app/data/models/product_model.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:node_mobile/app/widgets/skeletons.dart';
import 'package:node_mobile/app/modules/cart/controllers/cart_controller.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text('NØDE'),
        actions: [
          Obx(() => Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () => Get.toNamed(Routes.CART)),
              if (Get.find<CartController>().items.isNotEmpty)
                Positioned(
                  right: 4, top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: kAccent, shape: BoxShape.circle),
                    child: Text('${Get.find<CartController>().items.length}',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          )),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: kPrimary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(radius: 28, backgroundColor: Colors.white24, child: Icon(Icons.person, color: Colors.white, size: 28)),
                  const SizedBox(height: 8),
                  Obx(() => Text(controller.displayName.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white))),
                  Obx(() => Text(
                    controller.userEmail.value.isNotEmpty ? controller.userEmail.value : 'Guest',
                    style: const TextStyle(fontSize: 12, color: Colors.white60),
                  )),
                ],
              ),
            ),
            _drawerItem(Icons.person_outline, 'Profile', () { Get.back(); Get.toNamed(Routes.PROFILE); }),
            Obx(() {
              final count = Get.find<CartController>().items.length;
              return ListTile(
                leading: Icon(Icons.shopping_cart_outlined, color: kSecondary),
                title: Text('Cart', style: TextStyle(color: kPrimary)),
                trailing: count > 0
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(10)),
                        child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      )
                    : null,
                onTap: () { Get.back(); Get.toNamed(Routes.CART); },
              );
            }),
            _drawerItem(Icons.receipt_long_outlined, 'My Orders', () { Get.back(); Get.toNamed(Routes.ORDER_HISTORY); }),
            const Divider(),
            Obx(() => controller.isLoggedIn.value
                ? _drawerItem(Icons.logout, 'Sign Out', () { Get.back(); controller.logout(); }, color: Colors.red)
                : _drawerItem(Icons.login, 'Sign In', () { Get.back(); Get.toNamed(Routes.LOGIN); })),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) return const SkeletonProductGrid();
        return RefreshIndicator(
          onRefresh: () async => controller.fetchProducts(),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildSearchBar()),
              SliverToBoxAdapter(child: _buildBanner()),
              SliverToBoxAdapter(child: _buildCategoryFilter()),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.55,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (_, i) => _buildProductCard(controller.filteredProducts[i]),
                    childCount: controller.filteredProducts.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
        );
      }),
    );
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? kSecondary),
      title: Text(title, style: TextStyle(color: color ?? kPrimary)),
      onTap: onTap,
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: TextField(
        controller: controller.searchController,
        style: const TextStyle(color: kPrimary),
        decoration: InputDecoration(
          hintText: 'Search products...',
          hintStyle: TextStyle(color: kSecondary.withOpacity(0.5)),
          prefixIcon: Icon(Icons.search, color: kSecondary, size: 20),
          suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
              ? IconButton(icon: Icon(Icons.close, size: 16, color: kSecondary), onPressed: () { controller.searchController.clear(); controller.searchQuery.value = ''; })
              : const SizedBox.shrink()),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
        ),
        onChanged: (v) => controller.searchQuery.value = v,
      ),
    );
  }

  Widget _buildBanner() {
    final isGuest = controller.isGuest.value;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      height: 120,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(colors: [kPrimary, kPrimary.withOpacity(0.8)], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.bolt, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('NØDE Electronics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(
                  isGuest ? 'Browse products and add to cart.\nSign in to checkout.' : 'Premium electronics with fast delivery',
                  style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.85), height: 1.3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Obx(() {
      final cats = controller.categories;
      if (cats.isEmpty) return const SizedBox.shrink();
      return SizedBox(
        height: 36,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: cats.length + 1,
          itemBuilder: (_, i) {
            final curCat = controller.selectedCategory.value;
            final isSelected = i == 0 ? curCat.isEmpty : curCat == cats[i - 1];
            final label = i == 0 ? 'All' : cats[i - 1];
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => controller.selectedCategory.value = i == 0 ? '' : cats[i - 1],
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? kPrimary : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: isSelected ? kPrimary : kBorder),
                  ),
                  child: Center(
                    child: Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal, color: isSelected ? Colors.white : kPrimary)),
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildProductCard(Product product) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => Get.toNamed(Routes.DETAIL_PRODUCT, arguments: product),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  child: Container(
                    color: kBg,
                    child: Image.network(product.gambarUrl, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: kBg, child: const Icon(Icons.image, color: Colors.grey, size: 32))),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(product.nama, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, color: kPrimary), maxLines: 2, overflow: TextOverflow.ellipsis),
                      Text(product.kategori, style: TextStyle(fontSize: 10, color: kSecondary)),
                      const SizedBox(height: 4),
                      Text(formatRupiah(product.harga), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: kAccent)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
