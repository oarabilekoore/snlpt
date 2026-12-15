// Porter's stemming algorithm reduces English words to their base root 
// through five sequential steps of suffix stripping, governed by a
// word's measure ($m$).
// https://www.geeksforgeeks.org/nlp/porter-stemmer-technique-in-natural-language-processing/

module stemming

pub fn porter_stem(input string) string {
	mut word := input.to_lower()
	if word.len < 2 {
		return word
	}

	return word
}

pub struct StemmingRule {
	suffix      string
	replacement string
}

const plurals_rule = [StemmingRule{'sses', 'ss'}, StemmingRule{'ss', ''}, StemmingRule{'s', '#'}]
