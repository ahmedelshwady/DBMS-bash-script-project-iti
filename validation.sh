#! /usr/bin/bash
shopt -s extglob

object_name="[a-zA-Z0-9_-]+([a-zA-Z0-9_-])"
numbers="+([0-9])"
signed_numbers="@(-+([0-9])|+([0-9]))"
DB_DIR="./databases"
