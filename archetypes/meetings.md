{{- $name := .File.ContentBaseName -}}
{{- if eq $name "index" -}}
	{{- $name = path.Base (strings.TrimSuffix "/" .File.Dir) -}}
{{- end -}}
+++
title = {{ printf "%q" ($name | humanize | title) }}
date = {{ .Date }}
draft = true
meeting_start = ""
location = ""
meeting_type = "Regular"
purpose = ""
+++
