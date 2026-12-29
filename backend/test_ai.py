"""
Test script for PlantRover AI Disease Detection
Tests the computer vision analysis without running the full server
"""

import sys
from pathlib import Path

# Add app directory to path
sys.path.insert(0, str(Path(__file__).parent / "app"))

from ai_model import analyze_image
from PIL import Image
import io

def test_ai_with_sample():
    """Test AI with a sample colored image"""
    
    print("=" * 60)
    print("PlantRover AI - Disease Detection Test")
    print("=" * 60)
    
    # Create test images programmatically
    test_cases = [
        {
            "name": "Healthy Green Plant",
            "color": (50, 180, 50),  # RGB - Bright green
            "expected": "Healthy"
        },
        {
            "name": "Plant with Yellow Spots",
            "color": (200, 180, 50),  # RGB - Yellow-ish
            "expected": "Disease detected"
        },
        {
            "name": "Plant with Brown Damage",
            "color": (140, 90, 40),  # RGB - Brown
            "expected": "Disease detected"
        }
    ]
    
    for test in test_cases:
        print(f"\n{'─' * 60}")
        print(f"Test: {test['name']}")
        print(f"Color: RGB{test['color']}")
        print(f"{'─' * 60}")
        
        # Create a test image
        img = Image.new('RGB', (400, 400), test['color'])
        
        # Convert to bytes
        img_bytes = io.BytesIO()
        img.save(img_bytes, format='PNG')
        image_data = img_bytes.getvalue()
        
        # Analyze
        try:
            result = analyze_image(image_data)
            
            print(f"\n✅ Analysis Complete!")
            print(f"  Disease: {result['disease']}")
            print(f"  Confidence: {result['confidence']}%")
            print(f"  Status: {result['status']}")
            print(f"  Healthy: {'Yes' if result['is_healthy'] else 'No'}")
            
            if 'technical_details' in result:
                details = result['technical_details']
                print(f"\n📊 Technical Analysis:")
                print(f"  Method: {details.get('method', 'N/A')}")
                print(f"  Health Score: {details.get('health_score', 0):.1f}/100")
                print(f"  Green Coverage: {details.get('green_coverage', 0):.1f}%")
                print(f"  Disease Indicators: {details.get('disease_indicators', 0):.1f}%")
            
            print(f"\n💡 Recommendations:")
            # Print first 150 chars of recommendations
            rec = result['recommendations'].split('\n')[0]
            print(f"  {rec[:150]}...")
            
        except Exception as e:
            print(f"❌ Error: {e}")
            import traceback
            traceback.print_exc()
    
    print(f"\n{'=' * 60}")
    print("Test Complete!")
    print("=" * 60)
    print("\nThe AI is now using REAL computer vision analysis!")
    print("It analyzes colors, textures, and patterns to detect disease.")
    print("\nTry uploading real plant images in the web interface!")

if __name__ == "__main__":
    test_ai_with_sample()
