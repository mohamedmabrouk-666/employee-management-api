FROM python:3.11-slim

# Set the working directory inside the container
WORKDIR /employee-management-api

COPY requirements.txt .
# to update && upgrade to avoid the vulnerablities in our image 
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/* 

RUN python3 -m pip install --upgrade pip
RUN pip install -r requirements.txt

COPY . . 

EXPOSE 5000

# run the Flask application
CMD ["python", "app.py"]