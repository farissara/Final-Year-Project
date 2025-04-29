import mysql.connector
import openai
import os
import re
from flask import Flask, request, render_template, redirect, url_for, jsonify, session
from flask_cors import CORS
from dotenv import load_dotenv
from flask_session import Session  # Import Flask-Session
from flask_bcrypt import Bcrypt
from sklearn.metrics.pairwise import cosine_similarity
import numpy as np
from sklearn.preprocessing import StandardScaler

# Load environment variables from .env file
load_dotenv()

app = Flask(__name__)
CORS(app, supports_credentials=True)  # Ensure CORS supports credentials

# Set a unique SECRET_KEY 
app.config['SECRET_KEY'] = os.getenv('SECRET_KEY', 'supersecretkey123')

# Configure Flask Sessions
app.config['SESSION_TYPE'] = 'filesystem'  # Store session data in files
app.config['SESSION_PERMANENT'] = False  # Session expires when browser closes
app.config['SESSION_USE_SIGNER'] = True  # Encrypt session cookies
app.config['SESSION_COOKIE_HTTPONLY'] = True  # Secure session cookie
app.config['SESSION_COOKIE_SAMESITE'] = "None"  # Required for cross-origin cookies
app.config['SESSION_COOKIE_SECURE'] = True  # Ensure session cookies work with HTTPS

Session(app)
bcrypt = Bcrypt(app)


# Set OpenAI API key
openai.api_key = os.getenv('OPENAI_API_KEY')

# Database Connection
def get_db_connection():
    return mysql.connector.connect(
        host=os.getenv('DB_HOST'),
        user=os.getenv('DB_USER'),
        password=os.getenv('DB_PASSWORD'),
        database=os.getenv('DB_NAME')
    )

# Store conversation history manually in a global dictionary
chat_memory = {}

def store_chat_message(user_id, role, message):
    if user_id not in chat_memory:
        chat_memory[user_id] = []  # Initialize chat history for user
    chat_memory[user_id].append({"role": role, "message": message})  # Append new message

# Retrieve Last Messages 
def get_chat_history(user_id, limit=10):
    return chat_memory.get(user_id, [])[-limit:]  # Return last 'limit' messages


# Function to get embeddings from OpenAI
def get_embedding(text):
    response = openai.Embedding.create(
        model="text-embedding-ada-002",  # Use an embedding model 
        input=text
    )
    return response["data"][0]["embedding"]

# Function to create a "description" of each car for embedding
def get_car_description(car):
    return f"{car['name']} {car['model']} {car['car_type']} {car['fuel_type']} {car['transmission']} {car['number_of_doors']} {car['colour']} {car['cylinders']} with {car['horsepower']} HP priced at £{car['price']}"

# Fetch all cars and compute their embeddings 
def get_all_car_embeddings():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM cars")
    cars = cursor.fetchall()
    
    conn.close()

    car_embeddings = []
    for car in cars:
        description = get_car_description(car)
        embedding = get_embedding(description)
        car_embeddings.append((car, embedding))
    return car_embeddings

# Cache car embeddings 
car_embeddings_cache = get_all_car_embeddings()

# AI-generated SQL query to fetch relevant cars
def generate_sql_query(user_message, chat_history):
    context = " ".join([msg["message"] for msg in chat_history if msg["role"] == "user"])  # Combine past user queries
    
    prompt = f"""
    User query: "{user_message}"
    Conversation context: "{context}" (if applicable)
    
    Generate a SQL query to search the 'cars' table in MySQL. The table has these fields:
    - name (car name)
    - model (year)
    - price
    - fuel_type
    - car_type
    - horsepower
    - cylinders
    - number_of_doors
    - transmission
    - colour

    Ensure:
    - The query dynamically filters based on relevant fields detected in the user's message.
    - Consider past user messages for refinement (e.g., "Find something cheaper" should use previous filters).
    - The SQL avoids injection risks.
    - The response should contain **ONLY the SQL query**, without Markdown, explanations, or comments.
    """

    response = openai.ChatCompletion.create(
        model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
        messages=[{"role": "system", "content": "You are an SQL expert in car sales databases."},
                  {"role": "user", "content": prompt}],
        temperature=0
    )

    raw_query = response["choices"][0]["message"]["content"].strip()
    clean_query = raw_query.replace("```sql", "").replace("```", "").strip()

    return clean_query

# Fetch cars from database using the AI-generated SQL query
def fetch_car_data(user_message, user_id):
    # Primary method: SQL-based approach
    chat_history = get_chat_history(user_id)
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    sql_query = generate_sql_query(user_message, chat_history)

    if not sql_query.lower().startswith("select") or any(keyword in sql_query.lower() for keyword in ["drop", "delete", "insert", "update"]):
        conn.close()
        cars = None
    else:
        try:
            cursor.execute(sql_query)
            cars = cursor.fetchall()
            print("SQL-based cars:", cars)
        except mysql.connector.Error as err:
            print(f" SQL Execution Error: {err}")
            cars = None

    conn.close()

    # If SQL-based approach returns results, use them
    if cars:
        return cars

    # Fallback: Embedding-based approach
    user_embedding = get_embedding(user_message)
    similarities = []
    for car, car_embedding in car_embeddings_cache:
        similarity = cosine_similarity([user_embedding], [car_embedding])[0][0]
        similarities.append((car, similarity))
    
    similarities.sort(key=lambda x: x[1], reverse=True)
    top_cars = [car for car, _ in similarities[:3]]
    print("Embedding-based top_cars:", top_cars)

    return top_cars if top_cars else None


def generate_response(user_message, user_id, car_data):
    if not car_data:
        return [" Sorry, I couldn't find any cars matching your request. Try adjusting your preferences!"]

    chat_history = get_chat_history(user_id)
    context = " ".join([msg["message"] for msg in chat_history if msg["role"] == "user"])
    is_favorites_request = is_favorites_based_request(user_message)

    # For favorites-based requests, compute the closest favorite for each recommended car
    if is_favorites_request:
        favorites = get_user_favorites(user_id)
        favorite_features = np.array([extract_favorites_features(fav) for fav in favorites])
        scaler = StandardScaler()
        favorite_features = scaler.fit_transform(favorite_features)
        weights = np.array([0.2, 0.3, 0.1, 0.1, 0.25, 0.05])
        favorite_features = favorite_features * weights
        recommended_features = np.array([extract_favorites_features(car) for car in car_data])
        recommended_features = scaler.transform(recommended_features)
        recommended_features = recommended_features * weights

    responses = []
    for idx, car in enumerate(car_data[:3]):
        car_image = car.get('image_url', 'default.jpg')
        car_details_button = f"""
        <style>
            .details-btn {{
                display: inline-block;
                padding: 8px 14px;
                margin-top: 8px;
                background-color: #007bff;
                color: white;
                text-decoration: none;
                border-radius: 5px;
                font-size: 14px;
                font-weight: bold;
                transition: background-color 0.3s ease-in-out;
            }}
            .details-btn:hover {{
                background-color: #0056b3;
            }}
        </style>
        <a href='/car-details?id={car['id']}' class='details-btn'>View Details</a>
        """

        # Find the closest favorite for this recommendation
        closest_favorite = None
        if is_favorites_request and favorites:
            rec_features = recommended_features[idx]
            distances = [np.linalg.norm(rec_features - fav_features) for fav_features in favorite_features]
            closest_idx = np.argmin(distances)
            closest_favorite = favorites[closest_idx]

        prompt = f"""
        The user is looking for a car with the query: "{user_message}".
        Conversation context: "{context}".
        {"This recommendation is based on their favorite cars." if is_favorites_request else ""}
        {f"Specifically, this car is similar to their favorited {closest_favorite['model']} {closest_favorite['name']}." if closest_favorite else ""}
        **Car Details:**
        - Name: {car['model']} {car['name']}
        - Price: £{car['price']:,.0f}
        - Fuel Type: {car['fuel_type']}
        - Car Type: {car['car_type']}
        - Horsepower: {car['horsepower']} HP
        - Cylinders: {car['cylinders']}
        - Number of Doors: {car['number_of_doors']}
        - Colour: {car['colour']}
        - Transmission: {car['transmission']}

        **Instructions:**
        - You are an AI car sales assistant that provides **personalized recommendations**.
        - Do **not** repeat the car name, model, or price in your response (the system already displays them).
        - Describe **why this car matches the user's request** based on the query and context, and explain why it’s a great choice.
        - If this is based on favorites, mention that it aligns with their liked cars (but do not repeat the specific favorite car mentioned above).
        - Be accurate about the car's features (e.g., do not describe horsepower as 'impressive' if it is below 200 HP).
        - Be engaging but concise (1-2 sentences).
        - Never include car details inside asterisks (`** **`) or quotes.
        - Keep the response professional and friendly.
        """

        response = openai.ChatCompletion.create(
            model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
            messages=[
                {"role": "system", "content": "You are a car sales expert helping customers find their perfect vehicle."},
                {"role": "user", "content": prompt}
            ],
            temperature=0.8,
            max_tokens=200
        )

        ai_message = response["choices"][0]["message"]["content"].strip()

        formatted_message = f"""
        <div style='display: flex; align-items: center; padding: 10px; border-radius: 8px; background-color: #f8f9fa; margin-bottom: 10px;'>
            <img src='{car_image}' alt='{car['name']}' style='width: 120px; height: auto; margin-right: 15px; border-radius: 5px;'>
            <div>
                <b style='font-size: 16px;'>{car['model']} {car['name']} - £{car['price']:,.0f}</b><br>
                <span style='font-size: 14px;'>{ai_message}</span><br>
                {car_details_button}
            </div>
        </div>
        """

        responses.append(formatted_message)

    return responses


def is_greeting(user_message):
    prompt = f"""
    Determine if the following user message is only a greeting and not a full query (like "Hello", "Hi", "hi", "Good morning", etc.).
    Respond with ONLY "yes" or "no" (do not explain).

    User message: "{user_message}"
    """

    response = openai.ChatCompletion.create(
        model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
        messages=[{"role": "system", "content": "You are an AI assistant that detects greetings."},
                {"role": "user", "content": prompt}],
        temperature=0
)


    answer = response["choices"][0]["message"]["content"].strip().lower()
    return answer == "yes"
    
def generate_greeting(username=None):
    prompt = f"""
    Generate a natural, friendly greeting response for a car sales assistant.
    {"Include the username '" + username + "' in the greeting." if username else "Do not include a username."}
    Example responses:
    - With username: "Hello, {username}! I am your car sales assistant. How can I help you find your perfect car?"
    - Without username: "Hello! How can I assist you today with finding a car?"
    Keep it warm, professional, and concise.
    """
    response = openai.ChatCompletion.create(
        model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
        messages=[{"role": "system", "content": "You are a friendly car sales assistant."},
                  {"role": "user", "content": prompt}],
        temperature=0.7
    )
    return response["choices"][0]["message"]["content"].strip()

def is_car_related(user_message):
    prompt = f"""
    Determine if the following user message is related to cars or car recommendations.
    Examples of car-related messages: "Find me a sedan", "I want a car under $20k", "Recommend a hybrid car", "Electric", "Under 30000", "More cars".
    Examples of unrelated messages: "What's the weather like?", "Tell me a joke", "How are you?", "hows the weather today".
    Allow "Electric", "Under 30000", "Find me something between 30-40k" as car-related messages
    Respond with ONLY "yes" or "no" (do not explain).
    
    User message: "{user_message}"
    """
    
    response = openai.ChatCompletion.create(
        model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
        messages=[
            {"role": "system", "content": "You are an AI assistant that detects if a message is related to cars."},
            {"role": "user", "content": prompt}
        ],
        temperature=0
    )
    
    answer = response["choices"][0]["message"]["content"].strip().lower()
    return answer == "yes"

# Chatbot API Route
@app.route('/chatbot', methods=['POST'])
def chatbot():
    data = request.get_json()
    user_id = data.get("user_id", "default")  
    user_message = data.get("message", "").strip()

    if not user_message:
        return jsonify({"response": "Please enter a valid request."})

    store_chat_message(user_id, "user", user_message)

    if is_greeting(user_message):
        # Fetch username if user is logged in
        username = None
        if session.get("user_id"):
            conn = get_db_connection()
            cursor = conn.cursor(dictionary=True)
            cursor.execute("SELECT username FROM users WHERE id = %s", (session["user_id"],))
            user = cursor.fetchone()
            conn.close()
            if user:
                username = user["username"]

        greeting_response = generate_greeting(username)
        store_chat_message(user_id, "assistant", greeting_response)
        return jsonify({"response": greeting_response})
    
    if not is_car_related(user_message):
        response = "I’m sorry, I can only assist with car-related questions. How can I help you find a car?"
        store_chat_message(user_id, "assistant", response)
        return jsonify({"response": response})

    # Check if the user wants recommendations based on favorites
    if is_favorites_based_request(user_message):
        car_data = knn_recommendations_from_favorites(user_id, k=3)
        if not car_data:
            bot_responses = ["You don't have any favorites yet. Add some cars to your favorites to get personalized recommendations!"]
        else:
            bot_responses = generate_response(user_message, user_id, car_data)
    else:
        # Use the existing embedding-based approach for other queries
        car_data = fetch_car_data(user_message, user_id)
        if car_data:
            bot_responses = generate_response(user_message, user_id, car_data)
        else:
            bot_responses = [" Sorry, I couldn't find any cars matching your request. Try adjusting your preferences!"]

    for response in bot_responses:
        store_chat_message(user_id, "assistant", response)

    return jsonify({"response": bot_responses})



@app.route('/get_chat_history', methods=['GET'])
def get_chat_history_endpoint():
    if 'user_id' not in session:
        print("No user_id in session, returning 401")
        return jsonify({"response": "Please log in to access chat history!"}), 401
    user_id = str(session["user_id"])  # Ensure user_id is a string
    print(f"Fetching chat history for user_id: {user_id}")
    history = get_chat_history(user_id, limit=50)
    print(f"Chat history retrieved: {len(history)} messages")
    return jsonify({"history": history})

# --------------------------------- CAR LISTING --------------------------------------------------

@app.route('/cars', methods=['GET'])
def get_cars():
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT id, name, model, price, fuel_type, car_type, horsepower, cylinders, number_of_doors, colour, transmission, image_url FROM cars")
    cars = cursor.fetchall()
    conn.close()
    return jsonify(cars)  # Return car data as JSON

@app.route('/car/<int:car_id>', methods=['GET'])
def get_car_details(car_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM cars WHERE id = %s", (car_id,))
    car = cursor.fetchone()
    conn.close()

    if car:
        return jsonify(car)
    else:
        return jsonify({"error": "Car not found"}), 404


# --------------------------------- LOGIN / REGISTER--------------------------------------------------

@app.route('/check_session', methods=['GET'])
def check_session():
    if 'user_id' in session:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT username, email FROM users WHERE id = %s", (session['user_id'],))
        user = cursor.fetchone()
        conn.close()
        if user:
            return jsonify({"logged_in": True, "user_id": session["user_id"], "username": user["username"], "email": user["email"]})
        return jsonify({"logged_in": False})
    return jsonify({"logged_in": False})


@app.route('/register', methods=['POST'])
def register():
    data = request.get_json()
    username = data.get("username")
    email = data.get("email")
    password = data.get("password")

    if not username or not email or not password:
        return jsonify({"response": "Username, email, and password are required!"}), 400

    # Validate email format
    email_regex = r'^[^\s@]+@[^\s@]+\.[^\s@]+$'
    if not re.match(email_regex, email):
        return jsonify({"response": "Invalid email format!"}), 400

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    # Check if username or email already exists
    cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
    if cursor.fetchone():
        conn.close()
        return jsonify({"response": "Username already exists!"}), 400

    cursor.execute("SELECT * FROM users WHERE email = %s", (email,))
    if cursor.fetchone():
        conn.close()
        return jsonify({"response": "Email already exists!"}), 400

    # Hash password and insert user
    hashed_password = bcrypt.generate_password_hash(password).decode('utf-8')
    try:
        cursor.execute(
            "INSERT INTO users (username, email, password_hash) VALUES (%s, %s, %s)",
            (username, email, hashed_password)
        )
        conn.commit()
        return jsonify({"response": "User registered successfully!"})
    except mysql.connector.Error as err:
        print(f"Database Error: {err}")
        if err.errno == 1062:
            if 'username' in str(err).lower():
                return jsonify({"response": "Username already exists!"}), 400
            if 'email' in str(err).lower():
                return jsonify({"response": "Email already exists!"}), 400
        return jsonify({"response": f"Error: {err}"}), 500
    finally:
        conn.close()


# Serve the login page
@app.route("/login", methods=["GET"])
def login_page():
    return render_template("login.html")

# Handle login form submission
@app.route("/login", methods=["POST"])
def login():
    data = request.get_json()
    username = data.get("username")
    password = data.get("password")

    if not username or not password:
        return jsonify({"response": "Username and password required"}), 400

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT * FROM users WHERE username = %s", (username,))
    user = cursor.fetchone()
    conn.close()

    if user:
        session['user_id'] = user['id']  # Store user ID in session
        session.modified = True         # Ensure session is saved
        return jsonify({"response": "Login successful!", "user_id": user['id']})
    
    return jsonify({"response": "Invalid credentials"}), 401



@app.route('/logout', methods=['POST'])
def logout():
    session.pop('user_id', None)  # Remove user from session
    return jsonify({"response": "Logged out successfully"})

@app.route('/delete_account', methods=['POST'])
def delete_account():
    if 'user_id' not in session:
        return jsonify({"response": "Not logged in"}), 401

    user_id = session['user_id']
    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        # Delete user's favorites first (if any)
        cursor.execute("DELETE FROM favorites WHERE user_id = %s", (user_id,))
        # Delete the user account
        cursor.execute("DELETE FROM users WHERE id = %s", (user_id,))
        conn.commit()

        # Fully clear session after deletion
        session.clear()

        return jsonify({"response": "Account deleted successfully"})
    except mysql.connector.Error as err:
        print(f"Error deleting account: {err}")
        return jsonify({"response": "Error deleting account"}), 500
    finally:
        conn.close()

# --------------------------------- FAVORITES --------------------------------------------------


@app.route('/save_favorite', methods=['POST'])
def save_favorite():
    if 'user_id' not in session:
        return jsonify({"response": "Please log in to save favorites!"}), 401
    data = request.get_json()
    car_id = data.get("car_id")
    user_id = session["user_id"]

    conn = get_db_connection()
    cursor = conn.cursor()

    # Check if the car is already favorited
    cursor.execute("SELECT * FROM favorites WHERE user_id = %s AND car_id = %s", (user_id, car_id))
    existing_favorite = cursor.fetchone()

    if existing_favorite:
        conn.close()
        return jsonify({"response": "This car is already in your favorites!"}), 400

    try:
        cursor.execute("INSERT INTO favorites (user_id, car_id) VALUES (%s, %s)", (user_id, car_id))
        conn.commit()
        return jsonify({"response": "Car saved to favorites!"})
    except mysql.connector.Error as err:
        return jsonify({"response": f"Error: {err}"}), 400
    finally:
        conn.close()

@app.route('/get_favorites', methods=['GET'])
def get_favorites():
    if 'user_id' not in session:
        return jsonify({"response": "Please log in!"}), 401

    user_id = session["user_id"]
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    cursor.execute("""
        SELECT c.id, c.name, c.model, c.price, c.fuel_type, c.horsepower, c.cylinders, c.number_of_doors, c.transmission, c.car_type, c.image_url, c.colour
        FROM favorites f
        JOIN cars c ON f.car_id = c.id
        WHERE f.user_id = %s
    """, (user_id,))
    
    favorites = cursor.fetchall()
    conn.close()

    print("Favorites Fetched:", favorites)  

    return jsonify({"favorites": favorites})




@app.route('/remove_favorite', methods=['POST'])
def remove_favorite():
    if 'user_id' not in session:
        return jsonify({"response": "Please log in first!"}), 401

    data = request.get_json()
    car_id = data.get("car_id")
    user_id = session["user_id"]

    conn = get_db_connection()
    cursor = conn.cursor()

    try:
        cursor.execute("DELETE FROM favorites WHERE user_id = %s AND car_id = %s", (user_id, car_id))
        conn.commit()
        return jsonify({"response": "Car removed from favorites!"})
    except mysql.connector.Error as err:
        return jsonify({"response": f"Error: {err}"}), 400
    finally:
        conn.close()


# --------------------------------- KNN ALGORITHM --------------------------------------------------

def is_favorites_based_request(user_message):
    prompt = f"""
    Determine if the user message indicates a request for car recommendations based on their favorites.
    Examples: "Recommend something similar to my favorites", "Show me cars like the ones I liked", "Recommend a car for me", "Give me a car recommendation".
    Respond with "yes" or "no".
    """
    response = openai.ChatCompletion.create(
        model="ft:gpt-4o-2024-08-06:dissertation:car-sales-chatbo:BBV0dSdZ",
        messages=[
            {"role": "system", "content": "You are an AI that detects user intent."},
            {"role": "user", "content": prompt + f"\nUser message: \"{user_message}\""}
        ],
        temperature=0
    )
    return response["choices"][0]["message"]["content"].strip().lower() == "yes"


def extract_favorites_features(car):
    features = [
        car["price"],
        car["horsepower"],
        car["cylinders"],
        car["number_of_doors"]
    ]
    fuel_types = {"Petrol": 0, "Electric": 1, "Hybrid": 2, "Diesel": 3}
    features.append(fuel_types.get(car["fuel_type"], 0))
    color_types = {
        "Black": 0,
        "White": 1,
        "Red": 2,
        "Blue": 3,
        "Silver": 4,
        "Grey": 5,
        "Green": 6,
        "Yellow": 7,
        "Other": 8
    }
    features.append(color_types.get(car.get("colour", "Other"), 8))
    return np.array(features)


# Fetch all cars and their features
def get_all_cars_excluding_favorites(favorites):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    favorite_ids = [fav["id"] for fav in favorites]
    if favorite_ids:
        placeholders = ",".join(["%s"] * len(favorite_ids))
        cursor.execute(f"SELECT * FROM cars WHERE id NOT IN ({placeholders})", tuple(favorite_ids))
    else:
        cursor.execute("SELECT * FROM cars")
    cars = cursor.fetchall()
    conn.close()
    return cars

# Fetch user's favorite cars
def get_user_favorites(user_id):
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT c.* FROM favorites f JOIN cars c ON f.car_id = c.id WHERE f.user_id = %s", (user_id,))
    favorites = cursor.fetchall()
    conn.close()
    return favorites


# KNN implementation
def knn_recommendations_from_favorites(user_id, k=3):
    favorites = get_user_favorites(user_id)
    print(f"Favorites for user_id {user_id}: {favorites}")

    if not favorites:
        return None

    all_cars = get_all_cars_excluding_favorites(favorites)
    if not all_cars:
        return None

    favorite_features = np.array([extract_favorites_features(fav) for fav in favorites])
    all_car_features = np.array([extract_favorites_features(car) for car in all_cars])

    scaler = StandardScaler()
    favorite_features = scaler.fit_transform(favorite_features)
    all_car_features = scaler.transform(all_car_features)

    # Adjusted weights: price: 0.2, horsepower: 0.35, cylinders: 0.1, doors: 0.1, fuel_type: 0.25
    weights = np.array([0.2, 0.3, 0.1, 0.1, 0.25, 0.05])
    favorite_features = favorite_features * weights
    all_car_features = all_car_features * weights

    recommendations = []
    for fav_features in favorite_features:
        distances = []
        for i, car_features in enumerate(all_car_features):
            distance = np.linalg.norm(fav_features - car_features)
            distances.append((all_cars[i], distance))
        
        distances.sort(key=lambda x: x[1])
        recommendations.extend(distances[:k])

    recommendations.sort(key=lambda x: x[1])
    unique_recommendations = []
    seen_ids = set()
    seen_car_types = set()
    
    favorite_car_types = set(fav["car_type"] for fav in favorites)
    for car_type in favorite_car_types:
        for car, _ in recommendations:
            if car["id"] not in seen_ids and car["car_type"] == car_type:
                unique_recommendations.append(car)
                seen_ids.add(car["id"])
                seen_car_types.add(car["car_type"])
                break
            if len(unique_recommendations) >= k:
                break

    if len(unique_recommendations) < k:
        for car, _ in recommendations:
            if car["id"] not in seen_ids:
                unique_recommendations.append(car)
                seen_ids.add(car["id"])
                if len(unique_recommendations) >= k:
                    break

    return unique_recommendations if unique_recommendations else None



# --------------------------------- Rendering --------------------------------------------------
@app.route("/")
def home():
    return render_template("index.html")

@app.route("/about")
def about():
    return render_template("about.html")

@app.route("/contact")
def contact():
    return render_template("contact.html")

@app.route("/features")
def features():
    return render_template("features.html")

@app.route("/car")
def cars():
    return render_template("cars.html")

@app.route("/car-details")
def car_details():
    return render_template("car-details.html")

@app.route("/favorites")
def favorites():
    return render_template("favorites.html")

@app.route("/chat")
def chat():
    if 'user_id' not in session:
        return redirect(url_for('login'))
    return render_template("chat.html")

@app.route('/register-page')
def register_page():
    # if 'user_id' in session:
    #     return redirect(url_for('chat'))
    return render_template('register.html')

# --------------------------------- Submitting Contact Messages --------------------------------------------------

@app.route('/submit_contact', methods=['POST'])
def submit_contact():
    data = request.get_json()
    name = data.get("name")
    email = data.get("email")
    message = data.get("message")

    if not name or not email or not message:
        return jsonify({"response": "All fields are required!"}), 400

    user_id = session.get("user_id")

    conn = get_db_connection()
    cursor = conn.cursor()
    try:
        cursor.execute(
            "INSERT INTO contact_messages (user_id, name, email, message) VALUES (%s, %s, %s, %s)",
            (user_id, name, email, message)
        )
        conn.commit()
        return jsonify({"response": "Message sent successfully!"})
    except mysql.connector.Error as err:
        print(f"Database Error: {err}")
        return jsonify({"response": f"Error: {err}"}), 500
    finally:
        conn.close()

if __name__ == '__main__':
    app.run(debug=True, port=5001)