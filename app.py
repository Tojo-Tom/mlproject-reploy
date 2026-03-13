from flask import Flask, render_template

app = Flask(__name__)

@app.route('/')
def home():
    """Render the main ML dashboard (index.html)."""
    return render_template('index.html')

@app.route('/model/<model_name>')
def model_ui(model_name):
    """
    Render the generic model template for a specific model.
    In the future, this can pass customized data to the template based on model_name.
    """
    return render_template('model_template.html', model_name=model_name.replace('_', ' ').title())

if __name__ == '__main__':
    # Run the Flask app on port 5001
    app.run(debug=True, host='0.0.0.0', port=5001)
