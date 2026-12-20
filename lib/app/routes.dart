/// Route paths in one place, so screens never hard-code URLs.
abstract final class AppRoutes {
  static const items = '/';
  static const newItem = '/items/new';
  static const categories = '/categories';

  static String itemDetail(String id) => '/items/$id';
  static String editItem(String id) => '/items/$id/edit';
}
