// Check if user is logged in and adjust navbar
function checkLoginStatus() {
    let userId = sessionStorage.getItem("userId");
    let logoutBtn = document.getElementById("logoutBtn");
    let favoritesLink = document.getElementById("favoritesLink");

    if (!logoutBtn || !favoritesLink) return;

    if (userId) {
        logoutBtn.style.display = "inline-block";
        favoritesLink.style.display = "inline-block";
    } else {
        alert("Please log in first!");
        window.location.href = "/login";  // Flask route
    }
}

function updateNavbar() {
    const userId = sessionStorage.getItem("userId");
    const navLinks = document.getElementById("navLinks");

    if (!navLinks) return;

    let loginLi = Array.from(navLinks.getElementsByTagName("li")).find(li =>
        li.innerHTML.includes('class="login-btn"')
    );

    let chatbotLi = Array.from(navLinks.getElementsByTagName("li")).find(li =>
        li.innerHTML.includes('class="chatbot-btn"')
    );

    const currentPage = window.location.pathname; // 👈 Get current page path

    if (userId) {
        if (loginLi) loginLi.innerHTML = `<button onclick="logout()" id="logoutBtn">Logout</button>`;

        if (!chatbotLi && currentPage !== "/chat") {
            // 👈 Only create the Chatbot link if NOT on /chat
            chatbotLi = document.createElement("li");
            chatbotLi.innerHTML = `<a href="/chat" class="chatbot-btn">Chatbot</a>`;
            navLinks.insertBefore(chatbotLi, loginLi);
        }
    } else {
        if (loginLi) loginLi.innerHTML = `<a href="/login" class="login-btn">Login</a>`;
        if (chatbotLi) chatbotLi.remove();
    }
}


// Redirect to login or chat based on session
function redirectToLogin() {
    const userId = sessionStorage.getItem("userId");
    window.location.href = userId ? "/chat" : "/login";
}

document.addEventListener("DOMContentLoaded", () => {
    updateNavbar();

    const sendBtn = document.querySelector(".send-btn");
    const userInput = document.getElementById("userInput");

    if (sendBtn) sendBtn.addEventListener("click", sendMessage);
    if (userInput) {
        userInput.addEventListener("keypress", function (event) {
            if (event.key === "Enter") sendMessage();
        });
    }

    const chatWindow = document.getElementById("chatWindow");
    if (chatWindow) {
        chatWindow.addEventListener("click", function (event) {
            if (event.target.classList.contains("thumbs-down")) {
                let botMessage = event.target.closest(".bot-message").querySelector(".bot-text").textContent;
                let userMessage = event.target.closest(".bot-message").dataset.userMessage;
                let correction = prompt(`What should the chatbot have said instead?\nCurrent response: ${botMessage}`);
                if (correction) {
                    sendCorrection(userMessage, botMessage, correction);
                }
            }
        });
        loadChatHistory();
    }
    const contactForm = document.getElementById("contactForm");
    if (contactForm) {
        console.log("Contact form found, initializing");
        initContactForm();
    }
    const loginForm = document.getElementById("loginForm");
    if (loginForm) {
        loginForm.addEventListener("submit", function(event) {
            event.preventDefault();
            login();
        });
    }
    const registerForm = document.getElementById("registerForm");
    if (registerForm) {
        console.log("Register form found, initializing");
        registerForm.addEventListener("submit", function(event) {
            event.preventDefault();
            register();
        });
    }
});

function loadChatHistory() {
    let userId = sessionStorage.getItem("userId");
    console.log("Loading chat history for userId:", userId);
    if (!userId) {
        console.error("No userId found, redirecting to login");
        alert("Please log in to use the chatbot!");
        window.location.href = "/login-page";
        return;
    }

    const chatWindow = document.getElementById("chatWindow");
    if (!chatWindow) {
        console.error("chatWindow element not found");
        return;
    }

    chatWindow.innerHTML = "<div>Loading chat history...</div>";
    fetch("http://127.0.0.1:5001/get_chat_history", { method: "GET", credentials: "include" })
        .then(response => {
            console.log("Fetch response status:", response.status);
            return response.json();
        })
        .then(data => {
            console.log("Chat history response:", data);
            chatWindow.innerHTML = ""; // Clear loading message

            if (data.response) {
                console.error("Error from server:", data.response);
                alert(data.response);
                window.location.href = "/login-page";
                return;
            }

            const history = data.history || [];
            console.log("Rendering", history.length, "chat messages");

            if (history.length === 0) {
                console.log("No chat history found, triggering welcome message");
                displayWelcomeMessage();
            }

            history.forEach((message, index) => {
                console.log(`Rendering message ${index}:`, message);
                let messageDiv = document.createElement("div");
                messageDiv.classList.add(message.role === "user" ? "user-message" : "bot-message");

                if (message.role === "user") {
                    messageDiv.textContent = message.message;
                } else {
                    let innerHTML = `<span class='bot-text'>${message.message}</span>`;
                    if (message.message.includes("View Details")) {
                        let carId = extractCarId(message.message);
                        if (carId) {
                            innerHTML = `<span class='bot-text'>${message.message} <button onclick="saveToFavorites(${carId})" class="save-btn">❤️ Save to Favorites</button></span>`;
                        }
                    }
                    if (!message.message.includes("CarBot is typing")) {
                        innerHTML += `<button class="thumbs-up">👍</button><button class="thumbs-down">👎</button>`;
                    }
                    messageDiv.innerHTML = innerHTML;
                }

                chatWindow.appendChild(messageDiv);
            });

            chatWindow.scrollTop = chatWindow.scrollHeight;
            console.log("Chat history rendered successfully");
        })
        .catch(error => {
            console.error("Error loading chat history:", error);
            chatWindow.innerHTML = "";
            let errorDiv = document.createElement("div");
            errorDiv.classList.add("bot-message");
            errorDiv.innerHTML = `<span class='bot-text'>Error loading chat history. Please try refreshing the page.</span>`;
            chatWindow.appendChild(errorDiv);
            chatWindow.scrollTop = chatWindow.scrollHeight;
        });
}

function displayWelcomeMessage() {
    let userId = sessionStorage.getItem("userId");
    console.log("Attempting to display welcome message for userId:", userId);
    if (!userId) {
        console.error("No userId for welcome message, redirecting to login");
        alert("Please log in to use the chatbot!");
        window.location.href = "/login-page";
        return;
    }

    const chatWindow = document.getElementById("chatWindow");
    if (!chatWindow) {
        console.error("chatWindow not found for welcome message");
        return;
    }

    // Send a dummy greeting to trigger the backend's generate_greeting
    fetch("/chatbot", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: "hi", user_id: userId })
    })
    .then(response => {
        console.log("Welcome message fetch status:", response.status);
        return response.json();
    })
    .then(data => {
        console.log("Welcome message response:", data);
        let botMessageDiv = document.createElement("div");
        botMessageDiv.classList.add("bot-message");
        botMessageDiv.innerHTML = `<span class='bot-text'>${data.response}</span>`;
        chatWindow.appendChild(botMessageDiv);
        chatWindow.scrollTop = chatWindow.scrollHeight;
        console.log("Welcome message rendered");
    })
    .catch(error => {
        console.error("Error loading welcome message:", error);
        let botMessageDiv = document.createElement("div");
        botMessageDiv.classList.add("bot-message");
        botMessageDiv.innerHTML = `<span class='bot-text'>Error loading welcome message. Please try again.</span>`;
        chatWindow.appendChild(botMessageDiv);
        chatWindow.scrollTop = chatWindow.scrollHeight;
    });
}


// Send message to chatbot
function sendMessage() {
    let userInput = document.getElementById("userInput").value.trim();
    if (!userInput) return;

    let userId = sessionStorage.getItem("userId");
    if (!userId) {
        alert("Please log in to use the chatbot!");
        window.location.href = "/login";
        return;
    }

    let chatWindow = document.getElementById("chatWindow");

    let userMessageDiv = document.createElement("div");
    userMessageDiv.classList.add("user-message");
    userMessageDiv.textContent = userInput;
    chatWindow.appendChild(userMessageDiv);
    chatWindow.appendChild(document.createElement("br"));

    let typingIndicator = document.createElement("div");
    typingIndicator.classList.add("bot-message", "typing-indicator");
    typingIndicator.innerHTML = "<span class='bot-text'>CarBot is typing...</span>";
    chatWindow.appendChild(typingIndicator);
    chatWindow.scrollTop = chatWindow.scrollHeight;

    fetch("http://127.0.0.1:5001/chatbot", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ message: userInput, user_id: userId })
    })
        .then(response => response.json())
        .then(data => {
            typingIndicator.remove();
            let botResponses = data.response;
            if (Array.isArray(botResponses)) {
                botResponses.forEach(responseText => {
                    let botMessageDiv = document.createElement("div");
                    botMessageDiv.classList.add("bot-message");
                    botMessageDiv.dataset.userMessage = userInput;

                    let feedbackButtons = `
                        <button class="thumbs-up">👍</button>
                        <button class="thumbs-down">👎</button>
                    `;

                    if (responseText.includes("View Details")) {
                        let carId = extractCarId(responseText);
                        let saveButton = `<button onclick="saveToFavorites(${carId})" class="save-btn">❤️ Save to Favorites</button>`;
                        botMessageDiv.innerHTML = `<span class='bot-text'>${responseText} ${saveButton}</span>${feedbackButtons}`;
                    } else {
                        botMessageDiv.innerHTML = `<span class='bot-text'>${responseText}</span>${feedbackButtons}`;
                    }

                    chatWindow.appendChild(botMessageDiv);
                    chatWindow.appendChild(document.createElement("br"));
                });
            } else {
                let botMessageDiv = document.createElement("div");
                botMessageDiv.classList.add("bot-message");
                botMessageDiv.innerHTML = `<span class='bot-text'>${botResponses}</span>`;
                chatWindow.appendChild(botMessageDiv);
                chatWindow.appendChild(document.createElement("br"));
            }
            chatWindow.scrollTop = chatWindow.scrollHeight;
        })
        .catch(error => {
            console.error("Error:", error);
            typingIndicator.innerHTML = "<span class='bot-text'>Error loading response.</span>";
        });

    document.getElementById("userInput").value = "";
}

// Extract car ID from chatbot response
function extractCarId(responseText) {
    let match = responseText.match(/id=(\d+)/);
    return match ? match[1] : null;
}

// Save to favorites
function saveToFavorites(carId) {
    fetch("http://127.0.0.1:5001/save_favorite", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        credentials: "include",
        body: JSON.stringify({ car_id: carId })
    })
        .then(response => response.json())
        .then(data => alert(data.response))
        .catch(error => console.error("Error:", error));
}

// Remove favorite
function removeFavorite(carId) {
    fetch("http://127.0.0.1:5001/remove_favorite", {
        method: "POST",
        credentials: "include",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ car_id: carId })
    })
        .then(response => response.json())
        .then(data => {
            alert(data.response);
            fetchFavorites(); // Refresh list
        })
        .catch(error => console.error("Error:", error));
}

// Fetch all favorites
function fetchFavorites() {
    let favoritesList = document.getElementById("favoritesList");
    let userId = sessionStorage.getItem("userId");

    if (!userId) {
        alert("Please log in first!");
        window.location.href = "/login";
        return;
    }

    fetch("http://127.0.0.1:5001/get_favorites", { method: "GET", credentials: "include" })
        .then(response => response.json())
        .then(data => {
            favoritesList.innerHTML = "";

            if (!data.favorites || data.favorites.length === 0) {
                favoritesList.innerHTML = "<p>No favorite cars saved yet.</p>";
                return;
            }

            data.favorites.forEach(car => {
                let listItem = document.createElement("li");
                listItem.innerHTML = `
                    <div class="car-card" style="display: flex; align-items: center; padding: 10px;">
                        <img src="${car.image_url || 'default.jpg'}" alt="${car.name}" style="width: 100px; height: auto; margin-right: 15px; border-radius: 5px;">
                        <div>
                            <h3>${car.model} ${car.name}</h3>
                            <p><strong>Car Type:</strong> ${car.car_type}</p>
                            <p><strong>Fuel Type:</strong> ${car.fuel_type}</p>
                            <p><strong>Horsepower:</strong> ${car.horsepower} HP</p>
                            <p><strong>Transmission:</strong> ${car.transmission}</p>
                            <p><strong>Price:</strong> £${car.price.toLocaleString()}</p>
                            <button onclick="removeFavorite(${car.id})" class="remove-btn">❌ Remove</button>
                        </div>
                    </div>
                `;
                favoritesList.appendChild(listItem);
            });
        })
        .catch(error => console.error("Error fetching favorites:", error));
}


function initContactForm() {
    const contactForm = document.getElementById("contactForm");
    const nameInput = document.getElementById("name");
    const emailInput = document.getElementById("email");
    const formMessage = document.getElementById("formMessage");

    if (!contactForm || !nameInput || !emailInput || !formMessage) return;

    // Check session to auto-fill name and email
    fetch("http://127.0.0.1:5001/check_session", { method: "GET", credentials: "include" })
        .then(response => response.json())
        .then(data => {
            console.log("Check session response:", data);
            if (data.logged_in && data.username && data.email) {
                nameInput.value = data.username;
                nameInput.disabled = true; // Disable name field for logged-in users
                emailInput.value = data.email;
                emailInput.disabled = true; // Disable email field for logged-in users
            }
        })
        .catch(error => console.error("Error checking session:", error));

    // Handle form submission
    contactForm.addEventListener("submit", function(event) {
        event.preventDefault();

        const name = nameInput.value.trim();
        const email = emailInput.value.trim();
        const message = document.getElementById("message").value.trim();

        formMessage.textContent = "";
        formMessage.style.color = "";

        fetch("http://127.0.0.1:5001/submit_contact", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            credentials: "include",
            body: JSON.stringify({ name, email, message })
        })
        .then(response => response.json())
        .then(data => {
            console.log("Submit contact response:", data);
            formMessage.textContent = data.response;
            formMessage.style.color = data.response.includes("successfully") ? "green" : "red";
            if (data.response.includes("successfully")) {
                contactForm.reset();
                if (nameInput.disabled) {
                    nameInput.value = name; // Restore username if logged in
                }
                if (emailInput.disabled) {
                    emailInput.value = email; // Restore email if logged in
                }
            }
        })
        .catch(error => {
            console.error("Error submitting contact form:", error);
            formMessage.textContent = "Error submitting message. Please try again.";
            formMessage.style.color = "red";
        });
    });
}

// Login function
function login() {
    let username = document.getElementById("username").value.trim();
    let password = document.getElementById("password").value.trim();

    fetch("http://127.0.0.1:5001/login", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        credentials: "include",
        body: JSON.stringify({ username, password })
    })
        .then(response => response.json())
        .then(data => {
            alert(data.response);
            if (data.user_id) {
                sessionStorage.setItem("userId", data.user_id);
                window.location.href = "/chat";
            }
        })
        .catch(error => console.error("Error:", error));
}

// Register function
function register() {
    let username = document.getElementById("regUsername").value.trim();
    let email = document.getElementById("regEmail").value.trim();
    let password = document.getElementById("regPassword").value.trim();

    // Client-side email validation
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
        alert("Please enter a valid email address!");
        return;
    }

    fetch("/register", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ username, email, password })
    })
    .then(response => response.json())
    .then(data => {
        alert(data.response);
        if (data.response.includes("successfully")) {
            document.getElementById("registerForm").reset();
            window.location.href = "/login"; // Redirect to login page on success
        }
    })
    .catch(error => console.error("Register Error:", error));
}

// Logout
function logout() {
    fetch("http://127.0.0.1:5001/logout", {
        method: "POST",
        credentials: "include"
    })
        .then(response => response.json())
        .then(data => {
            alert(data.response);
            sessionStorage.removeItem("userId");
            window.location.href = "/login";
        })
        .catch(error => console.error("Error:", error));
}

function deleteAccount() {
    if (confirm("Are you sure you want to delete your account? This cannot be undone!")) {
        fetch("/delete_account", {
            method: "POST",
            credentials: "include",
        })
        .then(response => response.json())
        .then(data => {
            alert(data.response);
            if (data.response === "Account deleted successfully") {
                sessionStorage.removeItem("userId");
                window.location.href = "/login";
            }
        })
        .catch(error => console.error("Error deleting account:", error));
    }
}

function toggleMenu() {
    const navLinks = document.getElementById("navLinks");
    const hamburger = document.getElementById("hamburger");

    if (navLinks && hamburger) {
        navLinks.classList.toggle("show");
    }
}


