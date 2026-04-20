import 'package:enjaz_app/modules/classes/data/class_repository.dart';
import 'package:enjaz_app/modules/classes/model/class_room_model.dart';
import 'package:get/get.dart';

/// إدارة الصفوف (CRUD) — للمشرف.
class AdminClassesController extends GetxController {
  final ClassRepository _repo = Get.find<ClassRepository>();

  final RxList<ClassRoomModel> classes = <ClassRoomModel>[].obs;
  final RxBool loading = false.obs;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = true;
    try {
      classes.assignAll(await _repo.fetchAll());
    } finally {
      loading.value = false;
    }
  }

  Future<void> createClass(String name, String? description) async {
    await _repo.create(name: name, description: description);
    await load();
  }

  Future<void> updateClass(ClassRoomModel model) async {
    await _repo.update(model);
    await load();
  }

  Future<void> deleteClass(ClassRoomModel c) async {
    await _repo.delete(c.id);
    await load();
  }
}
