import 'package:get/get.dart';
import 'package:phum_kasikors/controller/farmer/weather_controller.dart';
import 'package:phum_kasikors/core/service/weather/weather_service.dart';

class WeatherBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<WeatherService>()) {
      Get.lazyPut<WeatherService>(() => WeatherService());
    }

    if (!Get.isRegistered<WeatherController>()) {
      Get.lazyPut<WeatherController>(
        () => WeatherController(weatherService: Get.find<WeatherService>()),
      );
    }
  }
}
