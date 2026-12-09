#!/bin/bash

set -e

cmd=(latexmk)

if [[ -f "latexmkrc" || -f ".latexmkrc" ]]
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
		# Same whitespace split and glob as upstream's unquoted $ACTION_OPTIONS
		# shellcheck disable=SC2086
		options=($ACTION_OPTIONS)
		for option in "${options[@]}"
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
