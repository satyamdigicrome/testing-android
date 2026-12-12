import 'package:hywork/features/posts/domain/models/profile_category.dart';

abstract class ProfileCategoriesRepository {
  Future<ProfileCategoryList> load();
  Future<ProfileCategory> create(String name);
  Future<ProfileCategory> rename(String id, String name);
  Future<int?> delete(String id);
  Future<ProfileCategoryList> reorder(List<String> ids);
}

class ProfileCategoryException implements Exception {
  const ProfileCategoryException(this.message, {this.sessionExpired = false});
  final String message;
  final bool sessionExpired;
}
