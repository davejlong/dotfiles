INSTALLERS=$(ls ./**/install.sh)

for i in "${INSTALLERS[@]}"; do
  bash $i
done
