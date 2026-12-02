#! /usr/bin/bash
shopt -s extglob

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
	
	read -p "Enter the range of cloumns you want to select: " start end
		
;;

*)
    echo "Invalid option please select a valid option"

;;

esac
REPLY=
done 














