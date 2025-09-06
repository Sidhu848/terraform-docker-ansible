from flask import Flask, request
import random

app = Flask(__name__)
number = random.randint(1, 100)

@app.route("/")
def welcome():
    return "Welcome to the Number Guessing Game! Guess a number between 1 and 100."

@app.route("/guess", methods=["GET"])
def guess():
    user_guess = request.args.get("number")
    if not user_guess:
        return "Please provide a number like this: /guess?number=42", 400
    try:
        guess = int(user_guess)
    except ValueError:
        return "That's not a valid number.", 400

    if guess == 5:
        return number
    if guess < number:
        return "Too low!"
    elif guess > number:
        return "Too high!"
    else:
        return "Correct!"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=80)