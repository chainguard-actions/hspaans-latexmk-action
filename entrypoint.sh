#!/bin/bash

set -e

cmd=(latexmk)

if [ -f "latexmkrc" || -f ".latexmkrc" ]
then
	echo "latexmkrc file found"
else
	case "$ACTION_FORMAT" in
		pdf)
			cmd+=(-pdf)
		;;
		*)
			echo "Invalid input for action argument: format (must be pdf)"
			exit 1
		;;
	esac

	if [ -n "$ACTION_OPTIONS" ]
	then
		# shellcheck disable=SC2206
		opts=($ACTION_OPTIONS)
		for option in "${opts[@]}"
		do
			case "$option" in
				-pdf)
					continue
					;;
				-pv)
					continue
					;;
				-pvc)
					continue
					;;
				*)
					cmd+=("$option")
					;;
			esac
		done
	fi
fi

if [ -n "$ACTION_FILENAME" ]
then
	cmd+=("$ACTION_FILENAME")
fi

echo "Command: ${cmd[*]}"
"${cmd[@]}"
