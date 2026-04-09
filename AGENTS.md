# AGENTS

## Objet du depot

Ce depot contient un outillage shell tres reduit pour rejouer un historique SVN dans Git, revision par revision.

## Regles de travail

- Traiter `SVN/` et `GIT/` comme des artefacts generes localement.
- Ne pas documenter le projet a partir du contenu de `SVN/` ou `GIT/`.
- Concentrer les analyses sur les scripts a la racine et sur la documentation.
- Preserver le caractere minimaliste du projet: scripts simples, dependances systeme standards, peu d'abstraction.
- Si de nouveaux scripts sont ajoutes, documenter leur role dans `README.md`.

## Fichiers centraux

- `init.sh`: initialise `revisions.txt`, `SVN/` et `GIT/`
- `import_next_revision.sh`: determine la revision suivante a importer
- `import_svn_revision_to_git.sh`: synchronise une revision SVN vers Git et committe

## Attentes pour les modifications

- Garder des scripts robustes (`set -euo pipefail`).
- Preferer des changements explicites et lisibles a des refactorings larges.
- Verifier que la documentation reste coherente avec le comportement reel des scripts.
