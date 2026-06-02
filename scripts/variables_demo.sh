#!/bin/bash
# variables_demo.sh — practicing variables and arguments

NAME="GetSkills"
DATE=$(date +%Y-%m-%d)

echo "Bootcamp: $NAME"
echo "Today: $DATE"
echo "Script name: $0"
echo "First argument: $1"
echo "All arguments: $@"
echo "Argument count: $#"
