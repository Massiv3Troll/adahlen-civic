{{- $name := .File.ContentBaseName -}}
{{- if eq $name "index" -}}
	{{- $name = path.Base (strings.TrimSuffix "/" .File.Dir) -}}
{{- end -}}
+++
title = {{ printf "%q" ($name | humanize | title) }}
date = {{ .Date }}
draft = true
categories = ["news"]
+++

Write the update here.