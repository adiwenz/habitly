from PIL import Image, ImageDraw, ImageFont
import os

def create_directory(path):
    if not os.path.exists(path):
        os.makedirs(path)

create_directory('assets')

# Colors
MARIGOLD = (250, 169, 0) # #FAA900
WHITE = (255, 255, 255)
TRANSPARENT = (255, 255, 255, 0)

# 1. App Icon (1024x1024)
# Marigold background, white simplified logo
def generate_app_icon():
    size = (1024, 1024)
    img = Image.new('RGB', size, MARIGOLD)
    draw = ImageDraw.Draw(img)
    
    # Draw a white circle
    center = (512, 512)
    radius = 300
    draw.ellipse([center[0]-radius, center[1]-radius, center[0]+radius, center[1]+radius], outline=WHITE, width=60)
    
    # Draw a checkmark
    # Points for checkmark
    points = [(350, 512), (480, 640), (674, 400)]
    draw.line(points, fill=WHITE, width=60, joint='curve')
    
    img.save('assets/app_icon.png')
    print("Generated assets/app_icon.png")

# 2. Splash Screen (1152x2436 - roughly iPhone X ratio, large enough)
# White background, Marigold Logo in center
def generate_splash():
    size = (1152, 2436)
    img = Image.new('RGB', size, WHITE)
    draw = ImageDraw.Draw(img)
    
    # Draw Marigold Logo in center
    center = (576, 1218)
    radius = 150
    
    # Marigold Circle
    draw.ellipse([center[0]-radius, center[1]-radius, center[0]+radius, center[1]+radius], outline=MARIGOLD, width=30)
    
    # Marigold Checkmark
    points = [(center[0]-80, center[1]), (center[0]-15, center[1]+65), (center[0]+80, center[1]-55)]
    draw.line(points, fill=MARIGOLD, width=30, joint='curve')
    
    img.save('assets/splash.png')
    print("Generated assets/splash.png")

# 3. Logo (Transparent, for branding if needed, 512x512)
def generate_logo():
    size = (512, 512)
    img = Image.new('RGBA', size, TRANSPARENT)
    draw = ImageDraw.Draw(img)
    
    center = (256, 256)
    radius = 200
    
    # Marigold Circle
    draw.ellipse([center[0]-radius, center[1]-radius, center[0]+radius, center[1]+radius], outline=MARIGOLD, width=40)
    
    # Marigold Checkmark
    points = [(center[0]-100, center[1]), (center[0]-20, center[1]+80), (center[0]+120, center[1]-80)]
    draw.line(points, fill=MARIGOLD, width=40, joint='curve')
    
    img.save('assets/logo.png')
    print("Generated assets/logo.png")

if __name__ == "__main__":
    try:
        generate_app_icon()
        generate_splash()
        generate_logo()
    except Exception as e:
        print(f"Error generating images: {e}")
        # Fallback if PIL not installed? 
        # Ensure user has PIL or we fail. Flutter env usually doesn't have PIL by default.
        # If this fails, I will have to use a simpler method or ask user.
        # But I'm an agent, I can try to install it or rely on pre-installed.
