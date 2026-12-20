/^\[\[packages\]\]$/ { name = "" }
/^name = / { name = $3; gsub(/"/, "", name) }
/^capsule_sha256 = "[0-9a-f]+"$/ {
  digest = $3; gsub(/"/, "", digest)
  if (name == "@oberon/uri") { package = digest; nc++ }
  if (name == "@oberon/stdlib") { stdlib = digest; ns++ }
}
END {
  if (nc != 1 || ns != 1 || length(package) != 64 || stdlib != "2a319118fa7d03727de170a5d325b6a0bd64a717c2fd8850b1ff6605045effc8") exit 1
  print package "  " capsule > output
}
