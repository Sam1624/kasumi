# wiki/

The source of the [kasumi wiki](https://github.com/Sam1624/kasumi/wiki). Pages link to each
other and to the repository with relative paths, so they also read well here;
`scripts/wiki.sh` turns those into wiki and `main` addresses and publishes the pages. The
release script runs it after a release.

English pages have English names, Russian pages Russian ones; `Home.md` and `Главная.md`
list them all, `_Sidebar.md` too. A new page goes into both lists and both languages.
