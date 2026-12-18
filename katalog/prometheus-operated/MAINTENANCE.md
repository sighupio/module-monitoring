# `prometheus-operated` Package Maintenance

To prepare a new release of this package:

1. Get the current upstream release and update local files:

   > [!IMPORTANT]
   > Run the following command from the `katalog` folder.

   ```bash
   export KUBE_PROMETHEUS_RELEASE=v0.18.0
   ../utils/pull-upstream.sh ${KUBE_PROMETHEUS_RELEASE} prometheus-operated
   ```
   Replace `KUBE_PROMETHEUS_RELEASE` with the current upstream release.

2. Check the differences introduced by pulling the upstream release and add the necessary patches, including the new version, in `kustomization.yaml`

3. Remove from `kubernetes-monitoring-rules.yml` the `CPUThrottlingHigh` alert.

4. Move `KubeClientCertificateExpiration`, `KubeSchedulerDown` and `KubeControllerManagerDown` alerts from `kubernetes-monitoring-rules.yml` to `configs/kubeadm/rules.yml`.
   Run `katalog/tests/kubeadm-only-alerts.sh` to verify it, CI runs it too.

5. Sync the new image to our registry in the [`monitoring` images.yaml file container-image-sync repository](https://github.com/sighupio/container-image-sync/blob/main/modules/monitoring/images.yml).

6. Update the Prometheus Agent manifests in the distribution with the new image:

   https://github.com/sighupio/distribution/blob/91b1edbd242bd453769c0ad69e6e82477b88922c/templates/distribution/manifests/monitoring/resources/prometheus-agent/prometheus-agent.yaml.tpl#L12

7. Make sure that all the files have the license headers:

   ```bash
   mise run add-license
   ```
8. There's a PrometheusAgent resource in the distribution that has the prometheus image tag hardcoded. Remember to update the tag there too:

https://github.com/sighupio/distribution/blob/main/templates/distribution/manifests/monitoring/resources/prometheus-agent/prometheus-agent.yaml.tpl

