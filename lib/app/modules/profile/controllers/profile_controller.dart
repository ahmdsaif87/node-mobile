import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import '../../../services/api_service.dart';
import '../../../services/geocode_service.dart';
import 'package:node_mobile/app/widgets/snackbar.dart';
import '../../../data/models/address_model.dart';

class ProfileController extends GetxController {
  final fullName = ''.obs;
  final email = ''.obs;
  final noHp = ''.obs;
  final isLoading = true.obs;
  final isUpdatingProfile = false.obs;
  final isSavingAddress = false.obs;
  final isDeletingAddress = Rxn<int>();
  final isSettingDefault = Rxn<int>();
  final isPickingLocation = false.obs;

  final addresses = <Address>[].obs;
  final isLoadingAddresses = false.obs;

  var fullNameController = TextEditingController();
  var noHpController = TextEditingController();

  var showAddressForm = false.obs;
  var addressLabelController = TextEditingController();
  var addressPhoneController = TextEditingController();
  var addressTextController = TextEditingController();
  var editingAddressId = 0.obs;
  var addressLatitude = 0.0.obs;
  var addressLongitude = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
    fetchAddresses();
  }

  void loadProfile() {
    isLoading.value = true;
    fullName.value = ApiService.userName ?? '';
    email.value = ApiService.userEmail ?? '';
    noHp.value = ApiService.userNoHp ?? '';
    fullNameController.text = fullName.value;
    noHpController.text = noHp.value;
    isLoading.value = false;
  }

  void updateProfile() async {
    if (isUpdatingProfile.value) return;
    isUpdatingProfile.value = true;
    try {
      await ApiService.put('/user/update', body: {
        'full_name': fullNameController.text,
        'no_hp': noHpController.text,
      });
      fullName.value = fullNameController.text;
      noHp.value = noHpController.text;
      Get.back();
      showSnackbar('Success', 'Profile updated');
    } on ApiException catch (e) {
      showSnackbar('Error', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', 'Failed to update profile', isError: true);
    } finally {
      isUpdatingProfile.value = false;
    }
  }

  void fetchAddresses() async {
    if (!ApiService.isLoggedIn) {
      isLoadingAddresses.value = false;
      return;
    }
    isLoadingAddresses.value = true;
    try {
      final response = await ApiService.get('/addresses');
      final list = response['data'];
      if (list != null && list is List) {
        addresses.value = list.map((e) => Address.fromMap(e)).toList();
      }
    } catch (e) {
      print('Error fetching addresses: $e');
    } finally {
      isLoadingAddresses.value = false;
    }
  }

  void openAddAddress() {
    editingAddressId.value = 0;
    addressLabelController.clear();
    addressPhoneController.text = ApiService.userNoHp ?? '';
    addressTextController.clear();
    addressLatitude.value = 0.0;
    addressLongitude.value = 0.0;
    showAddressForm.value = true;
  }

  void openEditAddress(Address addr) {
    editingAddressId.value = addr.id;
    addressLabelController.text = addr.label;
    addressPhoneController.text = addr.noHp ?? '';
    addressTextController.text = addr.alamat ?? '';
    addressLatitude.value = addr.latitude ?? 0.0;
    addressLongitude.value = addr.longitude ?? 0.0;
    showAddressForm.value = true;
  }

  void cancelAddressForm() {
    showAddressForm.value = false;
  }

  Future<void> pickLocation() async {
    if (isPickingLocation.value) return;
    isPickingLocation.value = true;
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showSnackbar('Error', 'Location service is disabled.', isError: true);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          showSnackbar('Error', 'Location permission denied.', isError: true);
          return;
        }
      }
      if (permission == LocationPermission.deniedForever) {
        showSnackbar('Error', 'Location permission permanently denied.', isError: true);
        return;
      }

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      addressLatitude.value = position.latitude;
      addressLongitude.value = position.longitude;

      final address = await GeocodeService.reverseGeocode(position.latitude, position.longitude);
      if (address != null) addressTextController.text = address;

      showSnackbar('Success', 'Location captured');
    } on MissingPluginException {
      showSnackbar('Info', 'GPS not available on this platform.');
    } catch (e) {
      showSnackbar('Error', 'Failed to get location', isError: true);
    } finally {
      isPickingLocation.value = false;
    }
  }

  Future<void> saveAddress() async {
    if (isSavingAddress.value) return;
    if (addressLabelController.text.isEmpty || addressTextController.text.isEmpty) {
      showSnackbar('Error', 'Label and address are required', isError: true);
      return;
    }

    isSavingAddress.value = true;
    final body = {
      'label': addressLabelController.text,
      'no_hp': addressPhoneController.text,
      'alamat': addressTextController.text,
      'latitude': addressLatitude.value != 0.0 ? addressLatitude.value : null,
      'longitude': addressLongitude.value != 0.0 ? addressLongitude.value : null,
    };

    try {
      if (editingAddressId.value == 0) {
        await ApiService.post('/addresses', body: body);
      } else {
        await ApiService.put('/addresses/${editingAddressId.value}', body: body);
      }
      showAddressForm.value = false;
      fetchAddresses();
      showSnackbar('Success', editingAddressId.value == 0 ? 'Address added' : 'Address updated');
    } on ApiException catch (e) {
      showSnackbar('Error', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', 'Failed to save address', isError: true);
    } finally {
      isSavingAddress.value = false;
    }
  }

  Future<void> deleteAddress(Address addr) async {
    if (isDeletingAddress.value != null) return;
    isDeletingAddress.value = addr.id;
    try {
      await ApiService.delete('/addresses/${addr.id}');
      fetchAddresses();
      showSnackbar('Deleted', 'Address removed');
    } on ApiException catch (e) {
      showSnackbar('Error', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', 'Failed to delete address', isError: true);
    } finally {
      isDeletingAddress.value = null;
    }
  }

  Future<void> setDefaultAddress(Address addr) async {
    if (isSettingDefault.value != null) return;
    isSettingDefault.value = addr.id;
    try {
      await ApiService.post('/addresses/${addr.id}/set-default');
      fetchAddresses();
      showSnackbar('Success', 'Default address updated');
    } on ApiException catch (e) {
      showSnackbar('Error', e.message, isError: true);
    } catch (e) {
      showSnackbar('Error', 'Failed to set default address', isError: true);
    } finally {
      isSettingDefault.value = null;
    }
  }

  @override
  void onClose() {
    fullNameController.dispose();
    noHpController.dispose();
    addressLabelController.dispose();
    addressPhoneController.dispose();
    addressTextController.dispose();
    super.onClose();
  }
}
