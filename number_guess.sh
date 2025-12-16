#!/bin/bash
# freeCodeCamp Number Guessing Game

PSQL="psql -X --username=freecodecamp --dbname=number_guess -t --no-align -q -c"

echo "Enter your username:"
read -r username

escaped_username=$(echo "$username" | sed "s/'/''/g")

user_id=$($PSQL "SELECT user_id FROM users WHERE username='$escaped_username';")
user_id=$(echo "$user_id" | xargs)

if [[ -z $user_id ]]; then
  $PSQL "INSERT INTO users(username) VALUES('$escaped_username');" >/dev/null
  user_id=$($PSQL "SELECT user_id FROM users WHERE username='$escaped_username';")
  user_id=$(echo "$user_id" | xargs)
  echo "Welcome, $username! It looks like this is your first time here."
else
  games_played=$($PSQL "SELECT COUNT(*) FROM games WHERE user_id=$user_id;")
  games_played=$(echo "$games_played" | xargs)

  best_game=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$user_id;")
  best_game=$(echo "$best_game" | xargs)

  echo "Welcome back, $username! You have played $games_played games, and your best game took $best_game guesses."
fi

secret_number=$((1 + RANDOM % 1000))
number_of_guesses=0

echo "Guess the secret number between 1 and 1000:"
while read -r guess; do
  number_of_guesses=$((number_of_guesses + 1))

  if ! [[ $guess =~ ^[0-9]+$ ]]; then
    echo "That is not an integer, guess again:"
    continue
  fi

  if (( guess < secret_number )); then
    echo "It's higher than that, guess again:"
    continue
  fi

  if (( guess > secret_number )); then
    echo "It's lower than that, guess again:"
    continue
  fi

  break
done

$PSQL "INSERT INTO games(user_id, guesses) VALUES($user_id, $number_of_guesses);" >/dev/null

echo "You guessed it in $number_of_guesses tries. The secret number was $secret_number. Nice job!"
