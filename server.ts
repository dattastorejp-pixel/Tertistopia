import express from 'express';
import {GoogleGenAI} from '@google/genai';
import path from 'path';
import {fileURLToPath} from 'url';
import dotenv from 'dotenv';

dotenv.config();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
app.use(express.json());

// Initialize Gemini SDK with process.env.GEMINI_API_KEY
const ai = new GoogleGenAI({apiKey: process.env.GEMINI_API_KEY || ''});

app.post('/api/ai/generate', async (req, res) => {
  try {
    const {prompt, context} = req.body;
    if (!prompt) {
      return res.status(400).json({error: 'Prompt is required'});
    }

    const systemInstruction = `You are an expert Godot 4.x game developer specializing in high-performance Android mobile game development, GDScript, and glowing neon UI/UX design. The user is building "Tetristopia", an Android landscape game. Provide clear, production-ready GDScript code snippets, project structure advice, or Godot 4 configuration tips based on the request.`;

    const response = await ai.models.generateContent({
      model: 'gemini-2.5-flash',
      contents: [
        {
          role: 'user',
          parts: [
            {
              text: `Context:\n${context || 'Tetristopia Godot 4.x Android starter project'}\n\nRequest:\n${prompt}`,
            },
          ],
        },
      ],
      config: {
        systemInstruction,
        temperature: 0.7,
      },
    });

    res.json({result: response.text});
  } catch (error: any) {
    console.error('Gemini API Error:', error);
    res.status(500).json({error: error.message || 'Internal server error'});
  }
});

// Vite middleware for development
if (process.env.NODE_ENV !== 'production') {
  const {createServer: createViteServer} = await import('vite');
  const vite = await createViteServer({
    server: {middlewareMode: true},
    appType: 'spa',
  });
  app.use(vite.middlewares);
} else {
  app.use(express.static(path.join(__dirname, 'dist')));
  app.get('*', (_, res) => {
    res.sendFile(path.join(__dirname, 'dist', 'index.html'));
  });
}

const PORT = 3000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`Server running on http://localhost:${PORT}`);
});
