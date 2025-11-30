# Machine Learning Setup Guide

## Current Status

⚠️ **ML dependencies are not included in the initial setup** to avoid dependency conflicts and keep the project lightweight during early development.

## When to Add ML Dependencies

Add TensorFlow Lite and ML Kit when you're ready to implement:
- Document OCR (text extraction from images)
- Storage prediction models
- On-device AI features

## Adding TensorFlow Lite

### Step 1: Install Dependencies

```bash
npm install --save @tensorflow/tfjs @tensorflow/tfjs-react-native
npm install --save @react-native-async-storage/async-storage
npm install --save expo-gl
```

### Step 2: Install Peer Dependencies

```bash
# For camera/image features
npm install --save expo-camera expo-image-picker

# For file system
npm install --save expo-file-system
```

### Step 3: Configure Babel

Add to `babel.config.js`:

```javascript
module.exports = function(api) {
  api.cache(true);
  return {
    presets: ['babel-preset-expo'],
    plugins: [
      ['@babel/plugin-transform-runtime', {
        helpers: true,
        regenerator: true,
      }],
    ],
  };
};
```

### Step 4: Initialize TensorFlow

Create `src/services/MLService.ts`:

```typescript
import * as tf from '@tensorflow/tfjs';
import '@tensorflow/tfjs-react-native';

export class MLService {
  private static initialized = false;

  static async initialize() {
    if (this.initialized) return;
    
    // Wait for TensorFlow to be ready
    await tf.ready();
    
    console.log('TensorFlow.js initialized');
    console.log('Backend:', tf.getBackend());
    
    this.initialized = true;
  }

  static async loadModel(modelPath: string) {
    await this.initialize();
    const model = await tf.loadLayersModel(modelPath);
    return model;
  }
}
```

## Adding ML Kit for OCR

### For Android

Add to `android/app/build.gradle`:

```gradle
dependencies {
    implementation 'com.google.mlkit:text-recognition:16.0.0'
}
```

### For iOS

Add to `ios/Podfile`:

```ruby
pod 'GoogleMLKit/TextRecognition', '~> 4.0.0'
```

### Usage Example

```typescript
import * as ImagePicker from 'expo-image-picker';
import { MLKit } from 'react-native-mlkit';

async function detectTextFromImage() {
  // Pick image
  const result = await ImagePicker.launchImageLibraryAsync({
    mediaTypes: ImagePicker.MediaTypeOptions.Images,
    quality: 1,
  });

  if (!result.canceled) {
    // Recognize text
    const text = await MLKit.recognizeText(result.assets[0].uri);
    console.log('Detected text:', text);
    return text;
  }
}
```

## Creating a Simple Prediction Model

### Storage Predictor Example

```typescript
import * as tf from '@tensorflow/tfjs';

export class StoragePredictor {
  private model: tf.LayersModel | null = null;

  async train(historicalData: Array<{date: Date, bytes: number}>) {
    // Prepare data
    const xs = historicalData.map((d, i) => i);
    const ys = historicalData.map(d => d.bytes);

    const xsTensor = tf.tensor2d(xs, [xs.length, 1]);
    const ysTensor = tf.tensor2d(ys, [ys.length, 1]);

    // Create simple linear model
    this.model = tf.sequential({
      layers: [
        tf.layers.dense({ units: 1, inputShape: [1] })
      ]
    });

    this.model.compile({
      optimizer: 'sgd',
      loss: 'meanSquaredError'
    });

    // Train
    await this.model.fit(xsTensor, ysTensor, {
      epochs: 100,
      verbose: 0
    });

    // Cleanup
    xsTensor.dispose();
    ysTensor.dispose();
  }

  async predict(daysFromNow: number): Promise<number> {
    if (!this.model) throw new Error('Model not trained');

    const input = tf.tensor2d([daysFromNow], [1, 1]);
    const prediction = this.model.predict(input) as tf.Tensor;
    const value = await prediction.data();
    
    input.dispose();
    prediction.dispose();

    return value[0];
  }
}
```

## Alternative: Simple Heuristics (No ML Required)

For MVP, you can use simple algorithms instead of ML:

### Linear Regression (Pure JavaScript)

```typescript
export function linearRegression(data: number[]): {slope: number, intercept: number} {
  const n = data.length;
  const xMean = data.reduce((sum, _, i) => sum + i, 0) / n;
  const yMean = data.reduce((sum, val) => sum + val, 0) / n;

  let numerator = 0;
  let denominator = 0;

  for (let i = 0; i < n; i++) {
    numerator += (i - xMean) * (data[i] - yMean);
    denominator += (i - xMean) ** 2;
  }

  const slope = numerator / denominator;
  const intercept = yMean - slope * xMean;

  return { slope, intercept };
}

export function predictStorage(historicalBytes: number[], daysAhead: number): number {
  const { slope, intercept } = linearRegression(historicalBytes);
  return slope * (historicalBytes.length + daysAhead) + intercept;
}
```

### Pattern Matching for Document Expiry

```typescript
export function extractExpiryDate(text: string): Date | null {
  // Common date patterns
  const patterns = [
    /expir(?:y|es|ed)?\s*:?\s*(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})/i,
    /valid until:?\s*(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})/i,
    /(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})/g,
  ];

  for (const pattern of patterns) {
    const match = text.match(pattern);
    if (match) {
      const [_, day, month, year] = match;
      return new Date(parseInt(year), parseInt(month) - 1, parseInt(day));
    }
  }

  return null;
}
```

## Recommended Approach for MVP

1. **Start without ML** - Use simple heuristics
2. **Add basic OCR** - Use Expo's camera and simple text detection
3. **Implement ML later** - Once core features work

## Performance Considerations

- **Model Size**: Keep models under 5MB for mobile
- **On-Device**: Always run inference on-device
- **Caching**: Cache model predictions
- **Lazy Loading**: Load models only when needed

## Testing ML Features

```typescript
import { MLService } from '../services/MLService';
import { StoragePredictor } from '../predictors/StoragePredictor';

describe('Storage Predictor', () => {
  it('should predict storage usage', async () => {
    await MLService.initialize();
    
    const predictor = new StoragePredictor();
    const mockData = [
      { date: new Date('2025-01-01'), bytes: 1000000 },
      { date: new Date('2025-01-02'), bytes: 1100000 },
      { date: new Date('2025-01-03'), bytes: 1200000 },
    ];

    await predictor.train(mockData);
    const prediction = await predictor.predict(7);

    expect(prediction).toBeGreaterThan(1200000);
  });
});
```

## Resources

- [TensorFlow.js for React Native](https://www.tensorflow.org/js/tutorials/setup#react_native)
- [ML Kit Documentation](https://developers.google.com/ml-kit)
- [Expo Camera](https://docs.expo.dev/versions/latest/sdk/camera/)
- [On-Device AI Best Practices](https://www.tensorflow.org/lite/guide)

## FAQ

**Q: Why not include ML dependencies from the start?**  
A: They cause version conflicts and increase complexity. Better to add when actually needed.

**Q: Can I use cloud ML instead?**  
A: No! 11:11 is privacy-first. All processing must be on-device.

**Q: What about Model size?**  
A: Use TensorFlow Lite models (<5MB). Compress and quantize for mobile.

**Q: Do I need ML for every feature?**  
A: No! Simple heuristics work great for MVP. Add ML only when needed.

---

**Next Steps**: Once you're ready to implement actual ML features, follow this guide step by step.
