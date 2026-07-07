# Variables
SHELL := /bin/bash

################
### Frontend ###
################

# Variables
FRONTEND_DIR := frontend
PACKAGE_MANAGER := npm
BUILD_CMD := $(PACKAGE_MANAGER) run build
INSTALL_CMD := $(PACKAGE_MANAGER) install

# Install dependencies
install:
	@echo "Installing dependencies..."
	cd $(FRONTEND_DIR) && $(INSTALL_CMD)

# Build the app
build: install
	@echo "Building the app..."
	cd $(FRONTEND_DIR) && $(BUILD_CMD)


################
### Backend  ###
################

# Variables
BACKEND_DIR := backend
APP_DIR := $(BACKEND_DIR)/llmchat
DJANGO_MANAGE := uv run --project .. python manage.py

# Install dependencies
python-install:
	@echo "Installing dependencies..."
	cd $(BACKEND_DIR) && uv sync

# Run the development server
runserver: python-install
	@echo "Starting Django development server..."
	cd $(APP_DIR) && $(DJANGO_MANAGE) runserver

# Apply database migrations
migrate: python-install
	@echo "Applying database migrations..."
	cd $(APP_DIR) && $(DJANGO_MANAGE) migrate

# Create a new migration based on changes to models
makemigrations: python-install
	@echo "Creating new migration..."
	cd $(APP_DIR) && $(DJANGO_MANAGE) makemigrations app

# Delete the database
database-delete:
	@echo "Deleting database..."
	cd $(APP_DIR) && rm -rf db.sqlite3 && rm -rf app/migrations

database-reset: database-delete makemigrations migrate
	@echo "Database reset complete."

# Clean up compiled Python files
clean:
	@echo "Cleaning up..."
	find . -name '*.pyc' -delete
	find . -name '__pycache__' -delete



################
### Docker   ###
################

# Variables
IMAGE_NAME := llm-chat
IMAGE_TAG := latest
CONTAINER_NAME := llm-chat-app

# Build Docker image
docker-build:
	@echo "Building Docker image..."
	docker build -t $(IMAGE_NAME):$(IMAGE_TAG) .

# Run Docker container
docker-run:
	@echo "Running Docker container..."
	docker run -d -p 8080:8080 --name $(CONTAINER_NAME) --env-file backend/.env $(IMAGE_NAME):$(IMAGE_TAG)

# Stop Docker container
docker-stop:
	@echo "Stopping Docker container..."
	docker stop $(CONTAINER_NAME) || true
	docker rm $(CONTAINER_NAME) || true

# View logs
docker-logs:
	@echo "Viewing Docker logs..."
	docker logs -f $(CONTAINER_NAME)

# Clean Docker resources
docker-clean: docker-stop
	@echo "Removing Docker image..."
	docker rmi $(IMAGE_NAME):$(IMAGE_TAG) || true



################
### Help     ###
################
help:
	@echo "Usage:"
	@echo ""
	@echo "Frontend:"
	@echo "  make install           - Install dependencies"
	@echo "  make build             - Build the app for production"
	@echo "Backend:"
	@echo "  make python-install    - Install dependencies"
	@echo "  make runserver         - Start the development server"
	@echo "  make migrate           - Apply database migrations"
	@echo "  make makemigrations    - Create new migrations"
	@echo "  make database-delete   - Delete database"
	@echo "  make database-reset    - Delete database and rebuild"
	@echo "  make clean             - Remove compiled files and caches"
	@echo "Docker:"
	@echo "  make docker-build      - Build Docker image"
	@echo "  make docker-run        - Run Docker container"
	@echo "  make docker-stop       - Stop and remove Docker container"
	@echo "  make docker-logs       - View Docker container logs"
	@echo "  make docker-clean      - Remove Docker image and container"
	@echo "Help:"
	@echo "  make help              - Display this help message"
