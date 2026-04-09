# svn2git

Prototype minimal de conversion d'un historique SVN vers Git.

Le projet ne cherche pas a analyser le contenu metier du depot importe. Son role est d'orchestrer une sequence simple:

1. recuperer la liste complete des revisions SVN dans `revisions.txt`
2. initialiser une copie de travail SVN et un depot Git local
3. rejouer chaque revision SVN dans Git en recopiant l'arborescence
4. creer un commit Git par revision SVN avec le message de commit SVN

## Fichiers utiles

- `init.sh` initialise le processus a partir d'une URL de depot SVN
- `import_next_revision.sh` calcule la revision suivante a importer
- `import_svn_revision_to_git.sh` importe une revision donnee dans Git

Les repertoires `SVN/` et `GIT/` sont des artefacts de travail generes localement. Ils servent d'entree et de sortie de la conversion, mais leur contenu n'est pas la source de verite du projet.

## Flux de travail

Initialisation:

```bash
./init.sh <svn-repo-url>
```

Cette commande:

- interroge `svn log`
- ecrit les revisions dans `revisions.txt`, de la plus ancienne a la plus recente
- cree `GIT/` comme depot Git vide
- cree `SVN/` comme copie de travail sur la premiere revision

Import d'une revision precise:

```bash
./import_svn_revision_to_git.sh r12345
```

Cette commande:

- met a jour `SVN/` sur la revision demandee
- synchronise `SVN/` vers `GIT/` avec `rsync`
- exclut `.svn` et `.git`
- ajoute les changements dans Git
- recupere le message SVN de la revision
- cree un commit Git si le contenu a change

Import de la revision suivante:

```bash
./import_next_revision.sh
```

Le script lit la revision courante de `SVN/`, cherche la suivante dans `revisions.txt`, puis delegue l'import a `import_svn_revision_to_git.sh`.

## Dependances

- `bash`
- `svn`
- `git`
- `rsync`
- `awk`
- `sed`
- `grep`
- `tac`

## Limites actuelles

- outil lineaire: pas de gestion des branches ou des tags
- pas de reprise automatique globale ni de boucle d'import complete
- auteurs et dates SVN non rehydrates dans les commits Git
- commit Git base uniquement sur `rNNNN - <message>`
- depend fortement de la structure d'une copie de travail locale dans `SVN/` et `GIT/`

## Resume

Ce depot est surtout un banc d'essai shell pour valider une mecanique de replay SVN vers Git, pas un convertisseur complet de migration.
