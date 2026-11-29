{{- define "vts.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "vts-%s" .Values.tenantName | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "vts.labels" -}}
app.kubernetes.io/name: vts
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app: {{ include "vts.fullname" . }}
{{- end -}}

{{- define "vts.image" -}}
{{- if .Values.image.digest -}}
{{- printf "%s@%s" .Values.image.repository .Values.image.digest -}}
{{- else -}}
{{- printf "%s:%s" .Values.image.repository (default "26.1" .Values.image.tag) -}}
{{- end -}}
{{- end -}}
