import 'package:flutter/foundation.dart';
import '../models/cluster.dart';

class ClusterProvider with ChangeNotifier {
  List<Cluster> _clusters = ClusterService.clusters;
  Cluster? _selectedCluster;
  bool _isLoading = false;
  String? _error;

  List<Cluster> get clusters => _clusters;
  Cluster? get selectedCluster => _selectedCluster;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void selectCluster(Cluster cluster) {
    _selectedCluster = cluster;
    notifyListeners();
  }

  void clearSelection() {
    _selectedCluster = null;
    notifyListeners();
  }

  Cluster? getClusterById(String clusterId) {
    try {
      return _clusters.firstWhere((c) => c.id == clusterId);
    } catch (e) {
      return null;
    }
  }

  List<Cluster> getClustersByService(String service) {
    return _clusters
        .where((c) => c.services
            .any((s) => s.toLowerCase().contains(service.toLowerCase())))
        .toList();
  }
}
