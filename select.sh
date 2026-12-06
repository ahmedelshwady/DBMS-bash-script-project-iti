#! /usr/bin/bash
shopt -s extglob

# the menu for the select option
echo "Choose what you want to select:"

while true
do
    option=$(zenity --list --title="Select Data" --text="Choose what you want to select:" --column="Options" select_all select_a_specific_column exit)

    if [[ $? -ne 0 ]]; then
        break
    fi

    case $option in


"exit")

	break
;;

"select_all")

    # printing the cloumn name
    headers=$(awk -F: -v all_cols="$(wc -l < "./databases/$current_database/.$tableName")" '{printf "%-18s", $1; if (NR < all_cols) printf "| "} END {printf "\n"}' "./databases/$current_database/.$tableName")

    # printing the data using by using a for loop to stop at the last cloumn (NF)
    data=$(awk -F, '{for (i = 1; i <= NF; i++) {printf "%-18s", $i; if (i < NF) printf "| "} printf "\n"}' "./databases/$current_database/$tableName")

	zenity --text-info --title="Table: $tableName" --width=600 --height=400 --font="Monospace" --filename=<(printf "%s\n%s" "$headers" "$data")

;;

"select_a_specific_column")

	 # the number of columns in each table  using wc -l to count the lines in each .table file
	 n_cols=$(wc -l < "./databases/$current_database/.$tableName")
	 
  	
  	# reading the user input
  	while true; do
  	
	input=$(zenity --forms --title="Select Columns" --text="Enter the range of column(s) you want to select:" --add-entry="Start" --add-entry="End")

	if [[ $? -ne 0 ]]; then
	    break
	fi

	IFS="|" read -r start end <<< "$input"

	# if the user input only one value then the end = start single column again
	if [[ -z $end ]]; then
		end=$start
	fi
	
	# making sure the user input only valid datatype (int)
	if  [[ $start =~ ^[0-9]+$ && $end =~ ^[0-9]+$ ]]; then
	
		# validating that the user must input a range from 1 to #_of_column (n_cols)
		# and the that the start must be smaller than the end
		if (( $start < 1 || $end > $n_cols || $start > $end || $start > $n_cols)); then
			zenity --error --text="Please enter a valid range (1-$n_cols)"
		else
			break
		fi
		
	else
			zenity --error --text="Please enter a valid range datatype"
		
	fi

	done
	
	# print the columns names
	headers=$(awk -F: -v start="$start" -v end="$end" '{if (NR >= start && NR <= end) {printf "%-15s", $1; if (NR < end) printf "| "}} END {printf "\n"}' "./databases/$current_database/.$tableName")
	
	# print the data
	data=$(awk -F, -v start="$start" -v end="$end" '{for (i = start; i <= end; i++) {printf "%-15s", $i; if (i < end) printf "| " } printf "\n"}' "./databases/$current_database/$tableName")

	zenity --text-info --title="Table: $tableName" --width=600 --height=400 --font="Monospace" --filename=<(printf "%s\n%s" "$headers" "$data")
;;


*)
    echo "Invalid option please select a valid option"

;;

esac
#REPLY=
done














