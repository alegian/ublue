#!/usr/bin/env bash
set -euo pipefail

recipe=${1:-recipes/recipe.yml}
fedora=$(awk '/^image-version:/ {print $2}' "$recipe")
[[ $fedora =~ ^[0-9]+$ ]]

# The rolling tags advance independently. Use only versioned tags present in both.
tag=$(
  for image in akmods akmods-nvidia-open; do
    skopeo list-tags "docker://ghcr.io/ublue-os/$image" |
      jq -r '.Tags | unique[]'
  done | grep -E "^main-$fedora-[0-9.]+-[0-9]+[.]fc$fedora[.]x86_64$" |
    sort | uniq -d | sort -V | tail -1
)
if [[ -z $tag ]]; then
  echo "No shared Fedora $fedora kernel found" >&2
  exit 1
fi

sed -Ei "s|(from=ghcr[.]io/ublue-os/akmods(-nvidia-open)?):main-[^,]+,|\1:$tag,|g" "$recipe"
for image in akmods akmods-nvidia-open; do
  if ! grep -Fq "from=ghcr.io/ublue-os/$image:$tag," "$recipe"; then
    echo "Expected $image:$tag in $recipe after updating kernel pins" >&2
    exit 1
  fi
done
echo "Using $tag for OpenRazer and NVIDIA"
