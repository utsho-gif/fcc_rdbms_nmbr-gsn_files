#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

echo "Enter your username:"
read NAME

USER=$($PSQL "select username, games_played, best_game from users where username='$NAME'")

if [[ -z $USER ]]
then
  echo "Welcome, $NAME! It looks like this is your first time here."
  $PSQL "insert into users(username) values('$NAME')" > /dev/null

else
  IFS='|' read USERNAME GAMES_PLAYED BEST_GAME <<< "$USER"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

SECRET_NUMBER=$((RANDOM % 1000 + 1))
GUESSES=0

echo "Guess the secret number between 1 and 1000:"
read GUESS
((GUESSES++))

while [[ $GUESS -ne $SECRET_NUMBER ]]
do 
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
  read GUESS
  ((GUESSES++))
done

echo "You guessed it in $GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"

$PSQL "update users set games_played = games_played + 1 where username='$NAME'" > /dev/null
$PSQL "UPDATE users SET best_game = $GUESSES WHERE username='$NAME' AND (best_game IS NULL OR best_game > $GUESSES)" > /dev/null