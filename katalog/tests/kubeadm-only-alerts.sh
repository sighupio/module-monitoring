#!/usr/bin/env bash
# Copyright (c) 2020 SIGHUP s.r.l All rights reserved.
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file.

# Alerts that depend on control-plane targets only scraped on kubeadm-based clusters (kubeadm-sm).
# They must be defined in configs/kubeadm/rules.yml and not in the generic prometheus-operated rules,
# otherwise they fire permanently on managed clusters (EKS, AKS, GKE).
# See katalog/prometheus-operated/MAINTENANCE.md.

set -e
set -u
set -o pipefail

generic_rules="katalog/prometheus-operated/kubernetes-monitoring-rules.yml"
kubeadm_rules="katalog/configs/kubeadm/rules.yml"
kubeadm_only_alerts="KubeControllerManagerDown KubeSchedulerDown KubeClientCertificateExpiration"

failed=0
for alert in ${kubeadm_only_alerts}; do
  generic_count=$(yq "[.spec.groups[].rules[] | select(.alert == \"${alert}\")] | length" "${generic_rules}")
  kubeadm_count=$(yq "[.spec.groups[].rules[] | select(.alert == \"${alert}\")] | length" "${kubeadm_rules}")

  if [ "${generic_count}" -ne 0 ]; then
    echo "FAIL: ${alert} is defined in ${generic_rules}, move it to ${kubeadm_rules}"
    failed=1
  fi
  if [ "${kubeadm_count}" -eq 0 ]; then
    echo "FAIL: ${alert} is not defined in ${kubeadm_rules}"
    failed=1
  fi
  if [ "${generic_count}" -eq 0 ] && [ "${kubeadm_count}" -ne 0 ]; then
    echo "OK: ${alert}"
  fi
done

exit "${failed}"
