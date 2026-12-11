#!/bin/sh
set -eu

CHECKSTYLE_VERSION=10.7.0
PMD_VERSION=7.21.0
JACOCO_VERSION=0.8.15

apt-get update
apt-get install -y --no-install-recommends \
	ant \
	ant-optional \
	ca-certificates \
	cpanminus \
	curl \
	doxygen \
	enscript \
	ghostscript \
	graphviz \
	libconfig-properties-perl \
	libdata-dump-perl \
	libhash-ordered-perl \
	libhtml-simpleparse-perl \
	libparams-validate-perl \
	libproc-background-perl \
	libxml-smart-perl \
	make \
	openjdk-25-jdk \
	perl \
	unzip \
	xauth \
	xvfb

cpanm --notest Config::Properties::Simple

sitelib=$(perl -MConfig -e 'print $Config{installsitelib}')
curl -fsSL https://github.com/web-cat/web-cat-subsystem-PerlForPlugins/archive/HEAD.tar.gz \
	| tar -xz -C "$sitelib" --strip-components=3 --wildcards '*/Resources/lib/'
cp -R --no-preserve=mode /plugin/plugin_dir/perllib/. "$sitelib/"

curl -fsSL -o "/plugin/plugin_dir/checkstyle/checkstyle-$CHECKSTYLE_VERSION-all.jar" \
	"https://github.com/checkstyle/checkstyle/releases/download/checkstyle-$CHECKSTYLE_VERSION/checkstyle-$CHECKSTYLE_VERSION-all.jar"

curl -fsSL -o /tmp/pmd.zip \
	"https://github.com/pmd/pmd/releases/download/pmd_releases/$PMD_VERSION/pmd-dist-$PMD_VERSION-bin.zip"
unzip -q /tmp/pmd.zip -d /plugin/plugin_dir/pmd

curl -fsSL -o /tmp/jacoco.zip \
	"https://github.com/jacoco/jacoco/releases/download/v$JACOCO_VERSION/jacoco-$JACOCO_VERSION.zip"
unzip -q -j /tmp/jacoco.zip lib/jacocoant.jar -d /plugin/plugin_dir/jacoco
unzip -q -j /tmp/jacoco.zip lib/jacocoagent.jar -d /plugin/student_dir/jacoco

apt-get purge -y --auto-remove cpanminus curl make unzip
rm -rf /var/lib/apt/lists/* /root/.cpanm /tmp/pmd.zip /tmp/jacoco.zip
