#!/bin/sh
for arg in "$@"; do
	case "$arg" in
		propsfile=*|crashfile=*|testsfile=*)
			chgrp student "${arg#*=}" && chmod g+rw "${arg#*=}"
			;;
	esac
done
exec sudo -u student /plugin/student_code java "$@"
