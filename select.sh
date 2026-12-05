#! /usr/bin/bash
shopt -s extglob

# the menu for the select option
echo "Choose what you want to select:"

select option in select_all select_a_specific_column exit

do
case $option in 

"exit")

	break
;;

"select_all")
	
	# printing the cloumn name
	awk -F: '{printf "%-8s", $1 ; if (NR > 1) printf " | "} END {printf "\n"}' "./databases/$current_database/.$tableName"

	# printing the data using by using a for loop to stop at the last cloumn (NF)
	awk -F: '{for (i = 1; i <= NF; i++) {printf "%-8s", $i ; if (i < NF) {printf " | "}} printf "\n"}' "./databases/$current_database/$tableName"
	
;;

"select_a_specific_column")
	
	read -p "Enter the range of column(s) you want to select: " start end
	# validate that the use input is not empty and looping until they provide corret input
		while [[ -z $end && -z $start ]]; do
			echo "please enter a valid range to be selected"
   			read -p "Enter the range of column(s) you want to select: " start end
		done
	
	# making sure the user input only valid datatype (int)
		while ! [[ $start =~ ^[0-9]+$ && $end =~ ^[0-9]+$ ]]; do
			echo "please enter a valid range (1-9)"
			read -p "Enter the range of column(s) you want to select: " start end
		done

	# validating that the user must input a range from 1 to #_of_column (n_cols)
	# and the that the start must be smaller than the end

	n_cols=$(wc -l < "./databases/$current_database/$.tableName") # the number of columns in each table  using wc -l to count the lines in each .table file

	while (( $start < 1 || $end > n_cols || $start > $end)); do
		echo "please enter a valide range (1-$n_cols)"
	        read -p "Enter the range of column(s) you want to select:" start end
	done
;;

*)
    echo "Invalid option please select a valid option"

;;

esac
REPLY=
done 














