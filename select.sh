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
	 input=$(zenity --forms --title="Select Data" \
	     --text="Use column names separated by commas. Use * for all columns. Filter is optional." \
	     --add-entry="Columns (name,name or *)" \
	     --add-entry="Filter column" \
	     --add-entry="Equals value")
	 if [[ $? -ne 0 ]]; then
	     continue
	 fi

	 IFS='|' read -r selected_columns filter_column filter_value <<< "$input"
	 result=$(awk -F ',' -v schema="./databases/$current_database/.$tableName" \
	     -v selected_columns="$selected_columns" \
	     -v filter_column="$filter_column" -v filter_value="$filter_value" '
	     BEGIN {
	         while ((getline line < schema) > 0) {
	             split(line, column, ":")
	             names[++column_count] = column[1]
             col_index[column[1]] = column_count
	         }
	         close(schema)

	         if (selected_columns == "" || selected_columns == "*") {
	             for (i=1; i<=column_count; i++) selected[i] = i
	             selected_count = column_count
	         } else {
	             selected_count = split(selected_columns, selected, ",")
	             for (i=1; i<=selected_count; i++) {
	                 gsub(/^ +| +$/, "", selected[i])
                 if (!(selected[i] in col_index)) {
	                     print "Unknown column: " selected[i]
	                     exit
	                 }
                 selected[i] = col_index[selected[i]]
	             }
	         }

	         if (filter_column != "") {
             if (!(filter_column in col_index) || filter_value == "") {
	                 print "Enter a valid filter column and a non-empty value."
	                 exit
	             }
             filter_index = col_index[filter_column]
	         }

	         output = ""
	         for (i=1; i<=selected_count; i++) {
	             if (i > 1) output = output ","
	             output = output names[selected[i]]
	         }
	         print output
	     }
	     NF > 0 && (!filter_index || $filter_index == filter_value) {
	         output = ""
	         for (i=1; i<=selected_count; i++) {
	             if (i > 1) output = output ","
             output = output $(selected[i])
	         }
	         print output
	     }
	 ' "./databases/$current_database/$tableName")
	zenity --text-info --title="Table: $tableName" --width=600 --height=400 --font="Monospace" --filename=<(printf "%s\n%s" "$headers" "$data")
;;


*)
    echo "Invalid option please select a valid option"

;;

esac
#REPLY=
done
