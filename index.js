import dotenv from 'dotenv';
import express from 'express';
import cors from 'cors';
import { createClient } from '@supabase/supabase-js';

// Load environment variables
dotenv.config();

const app = express();
const port = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Initialize Supabase Client
const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.SUPABASE_SERVICE_ROLE_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

// --- ROUTES ---

// Home
app.get('/', (req, res) => {
    res.json({ status: 'API is running', timestamp: new Date() });
});

//  POST /ask-jiji
app.post('/ask-jiji', async (req, res) => {
    try {
        const { query, user_id } = req.body;

        // Basic Input Validation
        if (!query || typeof query !== 'string') {
            return res.status(400).json({
                error: 'Invalid request. "query" field is required and must be a string.'
            });
        }

        // Mock Auth: Use dummy ID if none provided
        const activeUserId = user_id || 'a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11';

        console.log(`Received query: "${query}" from user: ${activeUserId}`);

        // Search Logic (Mocked AI Context)
        // Perform simple text search on title OR description
        const { data: resources, error: searchError } = await supabase
            .from('resources')
            .select('*')
            .or(`title.ilike.%${query}%,description.ilike.%${query}%`)
            .limit(3);

        if (searchError) {
            console.error('Supabase Search Error:', searchError);
            throw new Error('Database search failed');
        }

        // this generate Mocked AI Response
        let aiAnswer = '';
        if (resources && resources.length > 0) {
            aiAnswer = `I found ${resources.length} resources related to "${query}". Here is the top result: ${resources[0].description}`;
        } else {
            aiAnswer = `I'm sorry, I couldn't find any specific resources for "${query}" in our database yet.`;
        }

        // Log the Query to Database
        const { error: logError } = await supabase
            .from('queries')
            .insert([
                {
                    user_id: activeUserId,
                    query_text: query,
                    response_text: aiAnswer
                }
            ]);

        if (logError) {
            console.warn('Failed to log query:', logError.message);
        }

        // Return Response
        return res.status(200).json({
            answer: aiAnswer,
            resources: resources.map(r => ({
                type: r.type,
                title: r.title,
                desc: r.description,
                url: r.file_url
            })),
            meta: {
                query_time: new Date(),
                result_count: resources.length
            }
        });

    } catch (err) {
        console.error('Server Error:', err);
        return res.status(500).json({ error: 'Internal Server Error' });
    }
});

// Start Server
app.listen(port, () => {
    console.log(`Jiji Backend running on http://localhost:${port}`);
});