# Taint and Tolerations:
- Taint a node in your cluster with env=prod:NoSchedule
- Deploy 2 pods:
  - One without toleration -> should not be scheduled
  - One with toleration -> should be scheduled
# Resource Allocation:
- Create a dev namespace
- Apply a ResourceQuota and LimitRange to it
- Create two pods: one with explicit resources config, one without
- Observe how the pod behaves with default and quota enforcement

# PV, PVC and Storage Class:
- Create a dynamic PVC with default StorageClass and a Pod that stores data persistently. Also validate data persistency deleting and creating a new pod
