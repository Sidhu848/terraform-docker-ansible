from flask import Flask, request
import random

app = Flask(__name__)

# Generate the number once at startup
number = random.randint(1, 100)

@app.route('/guess')
def guess():
    user_guess = request.args.get("number")

    if not user_guess:
        return "Please provide a number like this: /guess?number=42", 400

    try:
        guess = int(user_guess)
    except ValueError:
        return "That's not a valid number.", 400

    if guess < number:
        return "Too low!"
    elif guess > number:
        return "Too high!"
    else:
        return "Correct!"

if __name__ == "__main__":
    app.run(debug=True)
