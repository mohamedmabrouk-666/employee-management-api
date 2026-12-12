FROM python:3.11-slim

# Set the working directory inside the container
WORKDIR /employee-management-api

COPY requirements.txt .

RUN python3 -m pip install --upgrade pip
RUN pip install -r requirements.txt

COPY . . 

EXPOSE 5000

# run the Flask application
CMD ["python", "app.py"]