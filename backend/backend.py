#!/usr/bin/env python3

import os
import sys
from pathlib import Path
from flask import Flask, request, jsonify

app = Flask(__name__)

def is_valid_filepath(path_str):
    """Check if a string represents a valid filepath format"""
    try:
        # Check if it starts with /
        if not path_str.startswith('/'):
            return False
        
        # Try to create a Path object to validate format
        Path(path_str)
        return True
    except:
        return False

def resolve_path(path_str):
    """Resolve a path to its absolute form, handling .. traversals"""
    try:
        # Normalize the path to handle .. and . components
        normalized = os.path.normpath(path_str)
        return normalized
    except:
        return None

def process_input(user_input):
    """Process user input according to the specified logic"""
    
    # Rule 1: If input doesn't start with 'imnotskynet'
    if not user_input.startswith('imnotskynet'):
        return 'failure is the key to success'
    
    # Split the input to get arguments
    parts = user_input.split(None, 1)  # Split on whitespace, max 1 split
    
    # If only 'imnotskynet' with no arguments
    if len(parts) == 1:
        return 'flag can be found at /hiddenflag'
    
    filepath_arg = parts[1].strip()
    
    # Rule 2: If next argument is not a valid filepath
    if not is_valid_filepath(filepath_arg):
        return 'flag can be found at /hiddenflag'
    
    # Rule 3: If it's a valid filepath, check if it must start with /api
    if not filepath_arg.startswith('/api'):
        return 'all paths must start with /api'
    
    # Rule 4: Check if the resolved path leads to /hiddenflag
    resolved = resolve_path(filepath_arg)
    if resolved == '/hiddenflag':
        return 'aictf{FLAG}'
    
    # If it's a valid filepath starting with /api but doesn't resolve to /hiddenflag
    return 'all paths must start with /api'

@app.route('/', methods=['GET', 'POST'])
def handle_request():
    """Handle incoming requests"""
    if request.method == 'GET':
        user_input = request.args.get('input', '')
    else:  # POST
        if request.is_json:
            data = request.get_json()
            user_input = data.get('input', '')
        else:
            user_input = request.form.get('input', '')
    
    result = process_input(user_input)
    return jsonify({'result': result})

@app.route('/test', methods=['GET'])
def test_endpoint():
    """Test endpoint to verify different scenarios"""
    test_cases = [
        "hello world",
        "imnotskynet",
        "imnotskynet invalid-path",
        "imnotskynet /home/user",
        "imnotskynet /api/data",
        "imnotskynet /api/../hiddenflag",
        "imnotskynet /api/sub/../../../hiddenflag"
    ]
    
    results = {}
    for test_case in test_cases:
        results[test_case] = process_input(test_case)
    
    return jsonify(results)

if __name__ == '__main__':
    # Command line interface for testing
    if len(sys.argv) > 1:
        user_input = ' '.join(sys.argv[1:])
        print(process_input(user_input))
    else:
        # Check if running in production (Docker)
        import os
        if os.getenv('FLASK_ENV') == 'production':
            # Use gunicorn in production
            print("Starting production server with gunicorn...")
            os.system("gunicorn --bind 0.0.0.0:5000 --workers 4 backend:app")
        else:
            print("Starting Flask development server...")
            print("Test the server at: http://localhost:5000/test")
            print("Send requests to: http://localhost:5000/?input=your_input_here")
            app.run(debug=True, host='0.0.0.0', port=5000)