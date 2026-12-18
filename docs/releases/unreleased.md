# Monitoring Module Release vTBD

Welcome to the latest release of the `monitoring` core module of the [`SIGHUP Distribution`](https://github.com/sighupio/distribution), maintained by team SIGHUP by ReeVo.

## New features 🎉

### kube-proxy-metrics

The `instance` label of kube-proxy metrics now contains the node name instead of `<node-ip>:18443`, making it more readable and aligned with node-exporter metrics. Custom alerts, recording rules or dashboards filtering kube-proxy metrics by `instance` need to be updated.

## Bug Fixes 🐞

### Prometheus

- Removed the `KubeControllerManagerDown` alert from the generic `kubernetes-monitoring-rules` PrometheusRule. It was added in v4.3.0 with the upstream control-plane alerts, but the alert uses `absent(up{job="kube-controller-manager"})`. The module only scrapes the kube-controller-manager with `kubeadm-sm`, so with `eks-sm`, `aks-sm` and `gke-sm` the alert fired permanently. The alert is still defined in `configs/kubeadm/rules.yml`, installed with `kubeadm-sm`, so on-premises and immutable clusters keep it.

## Update Guide 🦮

The furyctl tool now manages Module installations and upgrades. The instructions below are left for reference when using the legacy version of furyctl.

### Process

To upgrade the module run:

```bash
kustomize build <your-project-path> | kubectl apply -f - --server-side
```
