To build a complete, idiomatic V equivalent of Python's standard NLP toolkit (modeled after NLTK's core surface area), structure your implementation into six distinct phases. Each phase builds directly on the data structures of the previous one so you avoid circular dependencies and unnecessary heap allocations.

### Phase 1: Text Normalization & Tokenization (`tokenize` & `corpus`)

Establish the foundational text-splitting and filtering primitives before tackling morphological or statistical modules.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `sent_tokenize(text)` | `tokenize.sent_tokenize(text string) []string` | Punkt-style sentence boundary detector handling abbreviations (`Mr.`, `Dr.`, `e.g.`, `U.S.`) via a static lookup set before splitting on `.`, `!`, `?`. |
| `word_tokenize(text)` | `tokenize.word_tokenize(text string) []string` | Treebank-style single-pass byte scanner separating punctuation while keeping contractions (`n't`, `'s`, `'re`) as distinct tokens. |
| `RegexpTokenizer(pattern)` | `tokenize.regex_tokenize(text string, pat string) []string` | Wrapper around V's `regex` stdlib module for custom token extraction (e.g., `\w+`). |
| `TweetTokenizer()` | `tokenize.casual_tokenize(text string, reduce_len bool) []string` | Preserves hashtags, `@mentions`, URLs, emojis, and compresses repeated characters (`sooooo` -> `sooo`). |
| `stopwords.words(lang)` | `corpus.stopwords(lang string) map[string]bool` | Compile-time `$embed_file` lists loaded into $O(1)$ hash sets. |

---

### Phase 2: Morphological Analysis (`stem` & `lemmatize`)

Complete your current work in `stemming/porter.v` and expand to cover rule-based and lexicon-backed root reduction.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `PorterStemmer.stem(word)` | `stem.porter(word string) string` | Finish Steps 1b–5b and validate against the standard 23,000-word Martin Porter vocabulary test file. |
| `LancasterStemmer.stem(word)` | `stem.lancaster(word string) string` | Iterative suffix-stripping table (~120 rules) with `intact` and `continue` flags; faster and more aggressive than Porter. |
| `SnowballStemmer(lang)` | `stem.snowball_en(word string) string` | Porter2 specification (`R1`/`R2` region pointers instead of measure $m$, plus irregular handling for `generously`, `skies`, etc.). |
| `WordNetLemmatizer.lemmatize(w, pos)` | `lemmatize.lemmatize(word string, pos Pos) string` | Embedded exception dictionary (`noun.exc`, `verb.exc`, `adj.exc`, `adv.exc`) + WordNet's `morphy` suffix-detachment rules. |

---

### Phase 3: Frequency Distributions, N-Grams & Collocations (`metrics` & `util`)

Implement statistical text primitives over `[]string` token slices.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `FreqDist(tokens)` | `metrics.FreqDist` (`map[string]int` wrapper) | Methods: `.most_common(n int)`, `.freq(sample string) f64`, `.hapaxes() []string`, `.max() string`. |
| `ConditionalFreqDist` | `metrics.CondFreqDist` (`map[string]FreqDist`) | Tracks frequency distributions conditioned on a category or preceding tag/word. |
| `ngrams(tokens, n)` | `util.ngrams(tokens []string, n int) [][]string` | Zero-copy sub-slices `tokens[i..i+n]` for bigrams, trigrams, and arbitrary $n$-grams. |
| `everygrams(tokens, min, max)` | `util.everygrams(tokens []string, min int, max int) [][]string` | Generates all contiguous n-grams within `[min, max]`. |
| `BigramCollocationFinder` | `metrics.BigramFinder` | Scores candidate pairs using **PMI** (Pointwise Mutual Information), **Chi-Square**, and **Likelihood Ratio**. |

---

### Phase 4: Sequence Labeling & Chunking (`tag` & `chunk`)

Implement NLTK's exact tagging architecture so you can train weights in Python or V and run fast inference natively.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `RegexpTagger(patterns)` | `tag.RegexTagger` | Ordered list of `(regex.RE, string)` pairs applied sequentially as a fallback tagger. |
| `UnigramTagger` / `BigramTagger` | `tag.NgramTagger` | Context-backoff chain (`Trigram -> Bigram -> Unigram -> RegexTagger`) trained on `(word, tag)` pairs. |
| `PerceptronTagger` | `tag.PerceptronTagger` | NLTK's default POS tagger. Extract 16 contextual features (`i suffix`, `i-1 tag`, `i-2 tag`, `i-1 word`, etc.) and compute sparse dot products over `map[string]map[string]f64` weights. |
| `RegexpParser(grammar)` | `chunk.RegexpParser` | Converts POS-tagged sequences into `<DT>?<JJ>*<NN>+` tag-pattern strings and extracts Noun Phrases (`NP`) into a lightweight `Tree` struct. |
| `ne_chunk(tagged_tokens)` | `chunk.ne_chunk(tagged []TaggedToken) []Entity` | Rule/Perceptron-based Named Entity Recognizer identifying `PERSON`, `ORGANIZATION`, and `GPE`. |

---

### Phase 5: Vectorization, Similarity & String Metrics (`metrics` & `vectorize`)

Add document-level representation and edit-distance algorithms used in search, deduplication, and classification.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `edit_distance(s1, s2)` | `metrics.levenshtein(a string, b string) int` | Two-row dynamic programming matrix ($O(\min(M, N))$ space) with optional Damerau transposition support. |
| `jaccard_distance(set1, set2)` | `metrics.jaccard(a []string, b []string) f64` | $1 - \frac{\vert{}A \cap B\vert{}}{\vert{}A \cup B\vert{}}$ over hash sets. |
| `bleu_score(ref, hyp)` | `metrics.bleu(refs [][]string, hyp []string) f64` | Modified $n$-gram precision ($n=1..4$) with brevity penalty for translation/generation evaluation. |
| `CountVectorizer` / `TfidfVectorizer` | `vectorize.TfidfVectorizer` | Maps vocabulary to `int` IDs and outputs sparse document vectors (`map[int]f64`) with L2 normalization. |
| `cosine_distance(u, v)` | `metrics.cosine_similarity(u map[int]f64, v map[int]f64) f64` | Sparse dot-product intersection over shared non-zero indices. |

---

### Phase 6: Text Classification & Sentiment (`classify` & `sentiment`)

Round out the toolkit with lightweight supervised and lexicon-based analysis.

| Python Function / Class | V Signature & Module | Implementation Notes |
| --- | --- | --- |
| `NaiveBayesClassifier` | `classify.NaiveBayes` | Multinomial & Bernoulli log-probability classifier using Laplace smoothing (`log(P(w |
| `SentimentIntensityAnalyzer` | `sentiment.Vader` | VADER lexicon (~7,500 rated tokens + emojis) combined with 5 heuristic modifiers (negation window, capitalization boost, exclamation amplification, degree adverbs like *"very"*). |
| `accuracy` / `precision` / `recall` | `metrics.eval_report(gold []string, pred []string)` | Confusion matrix, per-class Precision, Recall, and macro/weighted F1 scores. |

---

### Recommended Milestones & Testing Strategy

1. **Differential Test Harness (`v test .`):** Generate a fixture JSON file from Python (`nltk`) containing 500 diverse sentences and their exact outputs for `word_tokenize`, `porter_stem`, `lemmatize`, `pos_tag`, and `vader`. Run V tests against this fixture at every milestone to guarantee 1:1 behavioral parity.
2. **Zero-Dependency Serialization:** Store trained Perceptron weights, VADER lexicons, and WordNet exception tables in compact binary or TSV formats embedded via `$embed_file`, keeping compilation fast and producing a single self-contained binary.
3. **Benchmarking:** Profile throughput on a 100,000-word corpus using `v -prod` to ensure allocation counts stay minimal (reusing buffers in tokenizers and stemmers).
