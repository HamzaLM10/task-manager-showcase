/// قائمة محفوظة محلياً مع وقت حفظها.
class CachedList<T> {
  const CachedList(this.items, this.cachedAt);

  final List<T> items;
  final DateTime cachedAt;
}
