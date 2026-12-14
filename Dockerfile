FROM alpine:3.25.0

RUN apk add aws-cli postgresql16-client

# --------------------------------------
# Package manifest: prints every installed package to the build log as
#   DGI-PKG <arch> <type> <name> <version>
# so security checks can read versions from the image build's job log.
# deb lines add the source package and source version, apk lines the origin
# (CVE databases index distro packages by source name); a jar whose file name
# has no version adds Implementation-Version/Bundle-Version from its manifest.
# Keep this as the last step of the final stage.
# --------------------------------------
RUN a=$(uname -m); \
  awk -v a="$a" '/^P:/{p=substr($0,3)} /^V:/{v=substr($0,3)} /^o:/{o=substr($0,3)} /^$/{if (p != "") print "DGI-PKG", a, "apk", p, v, o; p = v = o = ""} END{if (p != "") print "DGI-PKG", a, "apk", p, v, o}' /lib/apk/db/installed; \
  true
