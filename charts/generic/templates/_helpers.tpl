{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "generic.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "generic.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "generic.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "generic.labels" -}}
helm.sh/chart: {{ include "generic.scalar" (include "generic.chart" .) }}
app.kubernetes.io/name: {{ include "generic.scalar" (include "generic.name" .) }}
app.kubernetes.io/instance: {{ include "generic.scalar" .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ include "generic.scalar" .Release.Service }}
{{- end }}

{{- define "generic.deploymentLabels" -}}
{{- include "generic.labels" . }}
app.kubernetes.io/deployment: {{ include "generic.scalar" (include "generic.name" .) }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "generic.selectorLabels" -}}
app.kubernetes.io/name: {{ include "generic.scalar" (include "generic.name" .) }}
app.kubernetes.io/instance: {{ include "generic.scalar" .Release.Name }}
app.kubernetes.io/deployment: {{ include "generic.scalar" (include "generic.name" .) }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "generic.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "generic.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
One value (text, number or boolean) as a YAML scalar. It reads as it would
written as is: 80 and "80" are the number 80, "1Gi" is text, and " # ..." is a
comment. What would not read as one value (a line break, "a: b") is quoted, so
it stays text.
*/}}
{{- define "generic.scalar" -}}
{{- if not (kindIs "invalid" .) -}}
{{- $text := toString . | trim -}}
{{- $value := dict -}}
{{- if regexMatch "[\\n\\r\\x{85}\\x{2028}\\x{2029}]" $text -}}
{{- $text = toString . -}}
{{- else -}}
{{- $value = fromYaml (printf "value: %s" $text) -}}
{{- end -}}
{{- if or (not (hasKey $value "value")) (kindIs "string" $value.value) (kindIs "map" $value.value) (kindIs "slice" $value.value) -}}
{{- ternary $value.value $text (kindIs "string" $value.value) | quote -}}
{{- else if not (kindIs "invalid" $value.value) -}}
{{- $value.value | toJson -}}
{{- end -}}
{{- end -}}
{{- end }}

{{/*
A list of values, joined and quoted: (list "nginx" ":" "1.27") is "nginx:1.27".
*/}}
{{- define "generic.quoted" -}}
{{- $text := "" -}}
{{- range . -}}
{{- if not (kindIs "invalid" .) -}}
{{- $text = printf "%s%s" $text (toString .) -}}
{{- end -}}
{{- end -}}
{{- $text | quote -}}
{{- end }}

{{/*
toYaml, for a map or a list. toYaml writes text of several lines as a block,
where U+2028 and U+2029 end a line too, but "indent" does not indent what
follows them. JSON, which is YAML, escapes both. A map keeps one line per key,
since some templates print it after other keys.
*/}}
{{- define "generic.yaml" -}}
{{- $yaml := toYaml . -}}
{{- if regexMatch "[\\x{2028}\\x{2029}]" $yaml -}}
{{- if kindIs "map" . -}}
{{- $lines := list -}}
{{- range $key, $value := . -}}
{{- $lines = append $lines (printf "%s: %s" (toJson $key) (toJson $value)) -}}
{{- end -}}
{{- $lines | join "\n" | replace "\u0085" "\\u0085" -}}
{{- else -}}
{{- toJson . | replace "\u0085" "\\u0085" -}}
{{- end -}}
{{- else -}}
{{- $yaml -}}
{{- end -}}
{{- end }}

{{/*
Text of several lines under a key of a map, as a block. Quoted when it has a
line ending that "indent" does not know.
*/}}
{{- define "generic.block" -}}
{{- $text := toString . -}}
{{- if regexMatch "\\r[^\\n]|[\\x{85}\\x{2028}\\x{2029}]" $text -}}
{{- $text | quote -}}
{{- else -}}
| {{ $text | nindent 4 }}
{{- end -}}
{{- end }}
