FROM ubuntu:latest

#set the directory
WORKDIR /app

#copy the files 
COPY . /app

# Install system packages
RUN apt-get update && apt-get install -y python3 python3-pip python3-venv

# Create and activate virtualenv, install Flask
RUN python3 -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install flask

#expose 
Expose 80

#Run a command to start the command
CMD ["python3","app.py"]

