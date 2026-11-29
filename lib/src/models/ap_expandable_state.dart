import 'package:flutter/foundation.dart';

/// Tracks which expandable drawer item is open. Only one can be open at once.
class ApExpandableState extends ChangeNotifier {
  String? _expandedId;

  /// The id of the expanded item, or `null` when all are collapsed.
  String? get expandedId => _expandedId;

  /// Whether the item with [id] is currently expanded.
  bool isExpanded(String id) => _expandedId == id;

  /// Expands [id], collapsing any other item, or collapses it if it was open.
  void toggle(String id) {
    _expandedId = _expandedId == id ? null : id;
    notifyListeners();
  }

  /// Collapses every item.
  void collapseAll() {
    if (_expandedId == null) {
      return;
    }
    _expandedId = null;
    notifyListeners();
  }
}
