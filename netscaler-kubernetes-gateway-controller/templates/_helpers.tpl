{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}


{{- define "nsgcc.nodeWatchLabelSelectorToString" -}}
{{- $m := . -}}
{{- $parts := list -}}
{{- range $k := (keys $m | sortAlpha) -}}
{{- $parts = append $parts (printf "%s=%s" $k (toString (index $m $k))) -}}
{{- end -}}
{{- join "," $parts -}}
{{- end -}}

{{- define "nsgcconfigmap.fullname" -}}
{{- $name := default .Chart.Name "nsgc-configmap" .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define "netscaler-kubernetes-gateway-controller.serviceAccountName" -}}
{{- if .Values.gatewayController.serviceAccount.create -}}
    {{ default (include "netscaler-kubernetes-gateway-controller.fullname" .) .Values.gatewayController.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.gatewayController.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Prints "true" unless haResync.enabled is no, false, off or n (any case); the state ConfigMap and its Role follow it.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.haResyncEnabled" -}}
{{- if not (has ((.Values.haResync | default dict).enabled | toString | lower) (list "no" "false" "off" "n")) }}true{{ end -}}
{{- end -}}

{{/*
Per-release name of the HA resync state ConfigMap; the controller gets it in HA_DURABLE_CM_NAME.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.haResyncConfigMapName" -}}
{{- printf "%s-ha-resync-state" (include "netscaler-kubernetes-gateway-controller.fullname" .) -}}
{{- end -}}

{{/*
Quotes a haResync value; YAML numbers print as integers (1000000, not 1e+06).
*/}}
{{- define "netscaler-kubernetes-gateway-controller.haResyncValue" -}}
{{- if kindIs "float64" . }}{{ . | int64 | quote }}{{ else }}{{ . | quote }}{{ end -}}
{{- end -}}

{{/*
Maps a haResync yes/no value to "yes" or "no"; YAML reads an unquoted yes or no as a boolean.
*/}}
{{- define "netscaler-kubernetes-gateway-controller.haResyncYesNo" -}}
{{- $v := . | toString | lower -}}
{{- if has $v (list "yes" "true" "on" "y") }}"yes"{{ else if has $v (list "no" "false" "off" "n") }}"no"{{ else }}{{ . | quote }}{{ end -}}
{{- end -}}
