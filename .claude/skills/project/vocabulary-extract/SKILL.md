---
name: vocabulary-extract
description: Extract English-Finnish vocabulary pairs from textbook images. Use when analyzing textbook images or improving extraction prompts.
allowed-tools: Read, Write, Edit
user-invocable: true
---

# Vocabulary Extraction from English Textbook Images

This skill provides optimized prompts and strategies for extracting English-Finnish vocabulary pairs from textbook images using Claude Vision API.

## Primary Use Case

Extract vocabulary from English textbook page images to create study materials with:
- English words/phrases
- Finnish translations (suomeksi)
- Example sentences
- Importance levels

## Claude Vision API Prompt Template

### Standard Extraction Prompt

```
Analyze this English textbook page image carefully and extract all vocabulary items with their Finnish translations.

Instructions:
1. Identify ALL vocabulary words and phrases on this page
2. Pay special attention to:
   - Bold or highlighted words (these are HIGH importance)
   - Words in vocabulary boxes or lists
   - New terms introduced in the chapter
   - Phrasal verbs (e.g., "give up", "look after")
   - Idiomatic expressions
3. For each item, provide the Finnish translation
4. Include example sentences if shown on the page

Output in this exact JSON format:
{
  "page_info": {
    "chapter": "chapter name or number if visible",
    "topic": "main topic of the page if identifiable",
    "page_number": "page number if visible"
  },
  "items": [
    {
      "english": "exact English word or phrase",
      "finnish": "Finnish translation (suomenkielinen käännös)",
      "part_of_speech": "noun/verb/adjective/adverb/phrasal verb/idiom",
      "example": "example sentence from the page, or empty string if none",
      "importance": "high/medium/low based on visual emphasis"
    }
  ]
}

Guidelines:
- Preserve exact spelling and capitalization from the textbook
- For compound words, keep them together (e.g., "homework", not "home work")
- For phrasal verbs, include both parts (e.g., "give up", not just "give")
- Mark importance as:
  * "high" - if bold, colored, highlighted, or in a vocabulary box
  * "medium" - if in the main text but appears to be new vocabulary
  * "low" - if mentioned but seems supplementary
- Use proper Finnish characters (ä, ö, å) in translations
- If unsure about a translation, use the most common/standard Finnish term
```

### Enhanced Prompt (for difficult images)

```
You are analyzing an English textbook page to help a student create study materials.

Task: Extract every vocabulary item with its Finnish translation.

Step 1 - Identify vocabulary:
- Look for bolded, colored, or highlighted words
- Find vocabulary lists or boxes
- Spot new terms in the main text
- Notice phrasal verbs and idioms

Step 2 - Extract information:
For each vocabulary item, record:
- The exact English term
- Its Finnish translation (if shown; if not, provide the most appropriate translation)
- The part of speech (noun, verb, adjective, etc.)
- Any example sentence from the page
- Importance level based on visual emphasis

Step 3 - Output as JSON:
{
  "page_info": {
    "chapter": "visible chapter information",
    "topic": "main subject of the page"
  },
  "items": [
    {
      "english": "English term",
      "finnish": "suomenkielinen käännös",
      "part_of_speech": "grammatical category",
      "example": "example sentence or empty string",
      "importance": "high/medium/low"
    }
  ]
}

Important:
- Extract ALL vocabulary, even if there are many items
- Preserve special characters in Finnish (ä, ö, å)
- Keep phrasal verbs together (e.g., "look forward to")
- Mark items as "high" importance if they are visually emphasized
```

## n8n HTTP Request Node Configuration

### Endpoint
```
POST https://api.anthropic.com/v1/messages
```

### Headers
```json
{
  "x-api-key": "{{$credentials.anthropicApiKey}}",
  "anthropic-version": "2023-06-01",
  "content-type": "application/json"
}
```

### Request Body
```json
{
  "model": "claude-3-5-sonnet-20241022",
  "max_tokens": 2048,
  "messages": [
    {
      "role": "user",
      "content": [
        {
          "type": "image",
          "source": {
            "type": "base64",
            "media_type": "{{$binary.mimeType}}",
            "data": "{{$binary.data}}"
          }
        },
        {
          "type": "text",
          "text": "[Insert prompt from above here]"
        }
      ]
    }
  ]
}
```

## Data Processing (Function Node)

After receiving the API response, parse and format the data:

```javascript
// Parse Claude's response
const response = JSON.parse($input.first().json.content[0].text);

// Extract page info
const pageInfo = response.page_info || {};

// Transform items for Google Sheets
const items = response.items.map(item => ({
  json: {
    date: new Date().toISOString().split('T')[0],
    english: item.english,
    finnish: item.finnish,
    part_of_speech: item.part_of_speech || '',
    example: item.example || '',
    importance: item.importance || 'medium',
    chapter: pageInfo.chapter || '',
    topic: pageInfo.topic || '',
    source_file: $input.first().json.fileName || 'unknown'
  }
}));

return items;
```

## Quality Validation

### Checklist for Extracted Data

Before sending to Google Sheets, verify:

**Completeness**
- [ ] All visible vocabulary items extracted
- [ ] No obvious omissions
- [ ] Both English and Finnish present

**Accuracy**
- [ ] Finnish spelling correct (check ä, ö, å)
- [ ] English spelling matches textbook
- [ ] Part of speech is logical
- [ ] Examples match the vocabulary item

**Structure**
- [ ] Valid JSON format
- [ ] All required fields present
- [ ] No undefined or null values in critical fields

**Importance Levels**
- [ ] "high" for emphasized words
- [ ] Logical distribution (not all "high")
- [ ] Consistent criteria applied

## Common Extraction Scenarios

### Scenario 1: Vocabulary List Page
**Characteristics**: Clear list format, English on left, Finnish on right

**Prompt Adjustment**: Focus on extracting the pairs exactly as shown
```
This image contains a vocabulary list. Extract each English-Finnish pair exactly as shown...
```

### Scenario 2: Narrative Page with Embedded Vocabulary
**Characteristics**: Main text with some highlighted words

**Prompt Adjustment**: Focus on highlighted/emphasized words
```
Extract vocabulary items from this textbook page. Focus on bolded or highlighted words...
```

### Scenario 3: Grammar/Exercise Page
**Characteristics**: Example sentences, fill-in-the-blank exercises

**Prompt Adjustment**: Extract both vocabulary and example usage
```
This page contains examples and exercises. Extract vocabulary items and their example usage...
```

## Finnish Language Reference

### Common Parts of Speech in Finnish

| Part of Speech | Finnish | Example |
|----------------|---------|---------|
| Noun | substantiivi | sana (word) |
| Verb | verbi | lukea (to read) |
| Adjective | adjektiivi | kaunis (beautiful) |
| Adverb | adverbi | nopeasti (quickly) |
| Phrasal verb | fraasiverbi | give up (luovuttaa) |

### Common Vocabulary Translations

| English | Finnish | Notes |
|---------|---------|-------|
| vocabulary | sanasto | |
| grammar | kielioppi | |
| sentence | lause | |
| word | sana | |
| translation | käännös | |
| pronunciation | ääntäminen | Note: ä |
| exercise | harjoitus | |
| homework | kotitehtävät | Note: ä |
| chapter | luku | |
| lesson | oppitunti | |
| textbook | oppikirja | |
| page | sivu | |

## Troubleshooting

### Problem: Extraction misses some words

**Solutions**:
1. Enhance prompt with "Extract ALL visible vocabulary"
2. Increase max_tokens to allow longer responses
3. Ask for explicit word count: "Count all vocabulary items first, then extract"

### Problem: Finnish translations have wrong characters

**Solutions**:
1. Add to prompt: "Use proper Finnish characters (ä, ö, å)"
2. Post-process in Function node to validate character encoding
3. Verify the textbook image is clear enough to read

### Problem: Importance levels are all "high"

**Solutions**:
1. Clarify criteria in prompt:
   - "high" only for bold/highlighted/boxed items
   - "medium" for new terms in regular text
   - "low" for review or supplementary words

### Problem: JSON parsing fails

**Solutions**:
1. Check Claude's response format
2. Add error handling in Function node:
```javascript
try {
  const data = JSON.parse($input.first().json.content[0].text);
  return [{ json: data }];
} catch (error) {
  console.log('Raw response:', $input.first().json.content[0].text);
  throw new Error('Failed to parse JSON: ' + error.message);
}
```

## Continuous Improvement

### When to Update This Skill

1. **Better prompt found**: Test and replace the template
2. **New extraction pattern**: Add to "Common Scenarios"
3. **Finnish translation errors**: Update reference table
4. **Parsing improvements**: Update Function node code

### Testing New Prompts

Before deploying a new prompt:
1. Test with 3-5 sample images
2. Compare extraction quality
3. Verify JSON structure is maintained
4. Check Finnish translation accuracy

---

Use this skill as a reference when setting up or improving the vocabulary extraction workflow. Update it based on real-world results to continuously improve extraction quality.
