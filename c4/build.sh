# c4/build.sh -- flex built inside C4IX by its own configure and make
# (c4-pc's helios ~/gate/plans/plan-buildtools.md, T2). c4-pc's
# src/c4pc/buildtools/built.sh puts this tree on a disk, GNU m4's staged
# tree beside it (its usr/bin on PATH), and runs, from the tree's top,
# under ash:
#   ash c4/build.sh STAGE
# c4configure (C4IX's /bin) gives configure ash, Busybox's tools first on
# PATH, CC=c99 and C4IX's config.guess, config.sub and config.site; make
# is pdpmake. STAGE gets `make install DESTDIR=STAGE`: /usr/bin/flex and
# flex++, libfl.a, FlexLexer.h and the manuals.
#   --disable-nls          C4IX has the C locale only
#   --disable-shared       no shared libfl: C4IX's are c4rlink's, not
#                          libtool's
#   CPPFLAGS               size_t unsigned in every unit, as GNU code takes
#                          it (C4IX's is an int by default)
#   ac_cv_path_M4          the m4 flex runs when $M4 is not set and PATH
#                          has none: /usr/bin/m4, where the m4 package puts
#                          it (the build's own is the staged one on PATH,
#                          which flex finds by name)
# BUILT_CACHE: configure's cache file (built.sh's, on its disk).
# BUILT_SKIPCONF: a tree configured already (built.sh's BUILT_REUSE) is
# left as it is
set -u
STAGE=${1:?STAGE}
echo "== configure"
echo "m4: $(command -v m4)"
if [ -n "${BUILT_SKIPCONF:-}" ] && [ -f Makefile ]; then
  echo "configured already"
else
  c4configure --prefix=/usr --disable-nls --disable-shared --disable-silent-rules \
    CPPFLAGS=-D__C4IX_UNSIGNED_SIZE_T=1 ac_cv_path_M4=/usr/bin/m4 ${BUILT_CACHE:+--cache-file=$BUILT_CACHE}
  r=$?
  if [ $r != 0 ]; then echo "configure: $r"; tail -40 config.log; exit 1; fi
fi
# src and doc: what is installed (the rest is examples, tests, tools and
# the translations, which --disable-nls leaves empty)
echo "== make"
make SUBDIRS="src doc"
r=$?
[ $r = 0 ] || { echo "make: $r"; exit 2; }
echo "== install"
make install SUBDIRS="src doc" DESTDIR=$STAGE
r=$?
[ $r = 0 ] || { echo "make install: $r"; exit 3; }
echo "== done"
exit 0
