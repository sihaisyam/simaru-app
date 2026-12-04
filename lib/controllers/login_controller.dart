import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

import 'dart:convert';

class LoginController extends GetxController {
  var emailController = TextEditingController();
  var passwordController = TextEditingController();
  final tmp = GetStorage();
  var isLoading = false.obs;

  void login() async {
    if (isLoading.value) return;
    isLoading.value = true;

    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Email dan Password tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      isLoading.value = false;
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': emailController.text,
          'password': passwordController.text,
        }),
      );

      final responseBody = jsonDecode(response.body);
      if (response.statusCode == 200) {
        tmp.write('token', responseBody["access_token"]);
        tmp.write('username', responseBody["user"]["name"]);
        tmp.write('email', responseBody["user"]["email"]);
        Get.snackbar(
          "Success", //title
          "Selamat Datang!, " + responseBody["user"]["name"] , // message
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
        isLoading.value = false;
        Get.offNamed('/dashboard');
      } else {
        Get.snackbar(
          'Error',
          'Login gagal' + responseBody['message'],
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        isLoading.value = false;
      }
    } catch (e) {
      print(e);
      Get.snackbar(
        'Error',
        'Maaf server sedang tidur',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
