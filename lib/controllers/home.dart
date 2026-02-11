import 'package:get/get.dart';
import '../misc/enums.dart';

class Home extends GetxController {
  Rx<HomeState> homeState = HomeState.home.obs;

  changeHomeState({required HomeState state}) {
    homeState(state);
  }
}
