{{- define "medusa.image" -}}
{{- $tag := default .Chart.AppVersion .Values.image.tag -}}
{{- printf "%s/%s/%s:%s" .Values.image.registry .Values.image.owner .Values.image.repository $tag -}}
{{- end -}}

{{- define "medusa.selectorLabels" -}}
app.kubernetes.io/name: medusa
{{- end -}}
