import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import OpenAI from "openai";

admin.initializeApp();

/**
 * Cloud Function to process messages and request completions from OpenAI.
 * Expected payload: { conversationId: string, messages: Array<{ role: string, content: string }> }
 * Exposed Secret: OPENAI_API_KEY
 */
export const sendMessage = onCall({ secrets: ["OPENAI_API_KEY"] }, async (request) => {
  // Ensure the client call is authenticated
  if (!request.auth) {
    throw new HttpsError(
      "unauthenticated",
      "The function must be called while authenticated."
    );
  }

  const { conversationId, messages } = request.data;

  // Validate request parameters
  if (!conversationId || typeof conversationId !== "string") {
    throw new HttpsError(
      "invalid-argument",
      "The function must be called with a valid 'conversationId' string."
    );
  }

  if (!messages || !Array.isArray(messages)) {
    throw new HttpsError(
      "invalid-argument",
      "The function must be called with a 'messages' list representing history."
    );
  }

  // Retrieve secret from environment context
  const apiKey = process.env.OPENAI_API_KEY;
  if (!apiKey) {
    throw new HttpsError(
      "failed-precondition",
      "OpenAI API key is missing or not configured on the Firebase server."
    );
  }

  // Initialize OpenAI Client (with Gemini compatibility support)
  // Google API keys from AI Studio start with either 'AIzaSy' or 'AQ.', while OpenAI keys always start with 'sk-'
  const isGeminiKey = !apiKey.startsWith("sk-");
  const openai = new OpenAI({
    apiKey,
    baseURL: isGeminiKey ? "https://generativelanguage.googleapis.com/v1beta/openai/" : undefined,
  });

  try {
    // Select model dynamically based on key type
    const model = isGeminiKey ? "gemini-2.5-flash" : "gpt-4o-mini";

    // Call the Chat Completions API
    const response = await openai.chat.completions.create({
      model,
      messages: messages.map((msg: { role: string; content: string }) => ({
        role: msg.role === "user" || msg.role === "assistant" ? msg.role : "user",
        content: msg.content || "",
      })),
      max_tokens: 4096,
      temperature: 0.7,
    });

    const reply = response.choices[0]?.message?.content || "";

    // Return the response object to the Flutter client
    return { reply };
  } catch (err) {
    const error = err as Error;
    console.error("OpenAI Completions Error:", error);
    throw new HttpsError(
      "internal",
      error.message || "An error occurred while communicating with the AI service."
    );
  }
});
