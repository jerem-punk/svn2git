essai de conversion de repo svn=>git

pour tester on prend ce repo : https://svn.apache.org/repos/asf/subversion/trunk

# enregistrement des numéros de révisions dans un fichier texte

```bash
vn log -q https://svn.apache.org/repos/asf/subversion/trunk \
  | grep '^r' \
  | sed -E 's/^r([0-9]+).*/\1/' \
  | tac > revisions.txt
```



