import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:node_mobile/main.dart';
import 'package:node_mobile/app/widgets/skeletons.dart';
import 'package:node_mobile/app/routes/app_pages.dart';
import 'package:shimmer/shimmer.dart';
import 'package:node_mobile/app/utils/currency.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:node_mobile/app/services/api_service.dart';
import '../controllers/profile_controller.dart';
import '../../../data/models/address_model.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(title: const Text('Profile'), centerTitle: true),
      body: Obx(() {
        if (controller.isLoading.value) return const Center(child: CircularProgressIndicator(color: kAccent));
        if (!ApiService.isLoggedIn) {
          return Center(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text('Sign in to view profile', style: TextStyle(fontSize: 16, color: kSecondary)),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.offNamed(Routes.LOGIN),
                style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Get.offNamed(Routes.HOME), child: const Text('Back to Home', style: TextStyle(color: kAccent))),
            ]),
          );
        }
        return RefreshIndicator(
          onRefresh: () async { controller.loadProfile(); controller.fetchAddresses(); await Future.delayed(const Duration(milliseconds: 500)); },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(color: kAccent.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.person, size: 40, color: kAccent),
              ),
              const SizedBox(height: 6),
              Text(controller.email.value, style: TextStyle(color: kSecondary, fontSize: 13)),
              const SizedBox(height: 24),
              _buildField(controller.fullNameController, 'Full Name'),
              const SizedBox(height: 12),
              _buildField(controller.noHpController, 'Phone Number'),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity, height: 48,
                child: Obx(() => ElevatedButton(
                  onPressed: controller.isUpdatingProfile.value ? null : controller.updateProfile,
                  style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  child: controller.isUpdatingProfile.value
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                )),
              ),
              const SizedBox(height: 28),
              _buildAddressesSection(),
            ]),
          ),
        );
      }),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: kPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: kSecondary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent, width: 2)),
      ),
    );
  }

  Widget _buildAddressesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Addresses', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: kPrimary)),
          TextButton.icon(onPressed: controller.openAddAddress, icon: const Icon(Icons.add, size: 16, color: kAccent), label: const Text('Add', style: TextStyle(color: kAccent, fontSize: 13))),
        ]),
        if (controller.showAddressForm.value) _buildAddressForm(),
        Obx(() {
          if (controller.isLoadingAddresses.value) return Column(children: List.generate(2, (_) => _skeletonAddressCard()));
          if (controller.addresses.isEmpty) return Padding(padding: const EdgeInsets.all(24), child: Center(child: Text('No addresses yet', style: TextStyle(color: kSecondary, fontSize: 13))));
          return Column(children: controller.addresses.map((a) => _buildAddressCard(a)).toList());
        }),
      ],
    );
  }

  Widget _buildAddressForm() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
      child: Column(children: [
        _miniField(controller.addressLabelController, 'Label (Home, Office, etc)'),
        const SizedBox(height: 8),
        _miniField(controller.addressPhoneController, 'Phone'),
        const SizedBox(height: 8),
        _miniField(controller.addressTextController, 'Address', maxLines: 2),
        const SizedBox(height: 8),
        Obx(() {
          if (controller.addressLatitude.value == 0.0 && controller.addressLongitude.value == 0.0) return const SizedBox.shrink();
          return Container(
            height: 120, margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8), border: Border.all(color: kBorder)),
            clipBehavior: Clip.antiAlias,
            child: FlutterMap(
              options: MapOptions(center: LatLng(controller.addressLatitude.value, controller.addressLongitude.value), zoom: 14, interactionOptions: const InteractionOptions(flags: InteractiveFlag.none)),
              children: [
                TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.node.mobile'),
                MarkerLayer(markers: [Marker(point: LatLng(controller.addressLatitude.value, controller.addressLongitude.value), child: const Icon(Icons.location_on, color: Colors.red, size: 36))]),
              ],
            ),
          );
        }),
          Row(children: [
            Obx(() => Text(controller.addressLatitude.value == 0.0 ? 'GPS not set' : '${controller.addressLatitude.value.toStringAsFixed(4)}, ${controller.addressLongitude.value.toStringAsFixed(4)}', style: TextStyle(color: kSecondary, fontSize: 12))),
            const Spacer(),
            Obx(() => controller.isPickingLocation.value
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kAccent))
                : TextButton.icon(onPressed: controller.pickLocation, icon: const Icon(Icons.my_location, size: 16, color: kAccent), label: const Text('GPS', style: TextStyle(color: kAccent, fontSize: 12)))),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: controller.cancelAddressForm, child: Text('Cancel', style: TextStyle(color: kSecondary))),
            const SizedBox(width: 8),
            Obx(() => ElevatedButton(
              onPressed: controller.isSavingAddress.value ? null : controller.saveAddress,
              style: ElevatedButton.styleFrom(backgroundColor: kAccent, foregroundColor: Colors.white),
              child: controller.isSavingAddress.value
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save'),
            )),
          ]),
      ]),
    );
  }

  Widget _miniField(TextEditingController ctrl, String label, {int maxLines = 1}) {
    return TextField(controller: ctrl, maxLines: maxLines, style: const TextStyle(color: kPrimary, fontSize: 14),
      decoration: InputDecoration(labelText: label, labelStyle: TextStyle(color: kSecondary),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: kAccent)), isDense: true),
    );
  }

  Widget _buildAddressCard(Address addr) {
    return Card(
      color: Colors.white, margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: addr.isDefault ? kAccent : kBorder)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Icon(Icons.location_on_outlined, color: addr.isDefault ? kAccent : kSecondary, size: 22),
              const SizedBox(width: 8),
              Expanded(child: Text(addr.label, style: const TextStyle(fontWeight: FontWeight.bold, color: kPrimary, fontSize: 15))),
              if (addr.isDefault) Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: kAccent, borderRadius: BorderRadius.circular(4)), child: const Text('Default', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))),
            ]),
            if (addr.noHp != null && addr.noHp!.isNotEmpty) ...[const SizedBox(height: 6), Text(addr.noHp!, style: TextStyle(color: kSecondary, fontSize: 12))],
            if (addr.alamat != null && addr.alamat!.isNotEmpty) ...[const SizedBox(height: 2), Text(addr.alamat!, style: TextStyle(color: kSecondary, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis)],
            const Divider(height: 16, color: kBorder),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!addr.isDefault)
                  Obx(() => controller.isSettingDefault.value == addr.id
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: kAccent))
                      : _actionBtn(Icons.star_outline, 'Default', () => controller.setDefaultAddress(addr))),
                _actionBtn(Icons.edit_outlined, 'Edit', () => controller.openEditAddress(addr)),
                Obx(() => controller.isDeletingAddress.value == addr.id
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.red))
                    : _actionBtn(Icons.delete_outline, 'Delete', () => controller.deleteAddress(addr), color: Colors.red.shade400)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _skeletonAddressCard() {
    return Container(
      height: 100, margin: const EdgeInsets.only(bottom: 8),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade200,
        highlightColor: Colors.grey.shade100,
        child: Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), border: Border.all(color: kBorder)),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(width: 22, height: 22, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 8),
                Container(width: 100, height: 15, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              ]),
              const Spacer(),
              Container(width: 150, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              const SizedBox(height: 4),
              Container(width: 200, height: 12, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              const Spacer(),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                Container(width: 50, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
                const SizedBox(width: 8),
                Container(width: 40, height: 14, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4))),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    final c = color ?? kSecondary;
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: c),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 11, color: c, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}
