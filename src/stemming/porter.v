// Porter's stemming algorithm reduces English words to their base root
// through five sequential steps of suffix stripping, governed by a
// word's measure ($m$).
// More Information at:
// https://tartarus.org/martin/PorterStemmer/def.txt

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

fn change_suffix(w string, r StemmingRule) string {
	if w.ends_with(r.suffix) {
		return w[..w.len - r.suffix.len] + r.replacement
	}
	return w
}

fn is_stemmable(w string) bool { 
	for(int i = 0; i < TOTAL_NO_OF_STEMS; i++) {

	}
}

fn plurals_stemming(w string) string {
	mut word := w.to_lower()
	if word.len <= 2 {
		return word
	}
	word = change_suffix(word, StemmingRule{'sses', 'ss'})
	word = change_suffix(word, StemmingRule{'ies', 'i'})
	return word
}

fn is_vowel(w string, i int) bool {
	match w[i] {
		`a`, `e`, `i`, `o`, `u` {
			return true
		}
		`y` {
			return if i == 0 { false } else { !is_vowel(w, i - 1) }
		}
		else {
			return false
		}
	}
}

// the functons returns a count of how many vowel consonant pairs 
// in a word, 
fn measure(w string) int {
	mut m := 0
	mut i := 0
	n := w.len

	// Skip initial consonants [C]
	for i < n && !is_vowel(w, i) {
		i++
	}
	// Count (VC) pairs
	for i < n {
		for i < n && is_vowel(w, i) {
			i++
		}
		if i >= n {
			break
		}
		m++
		for i < n && !is_vowel(w, i) {
			i++
		}
	}
	return m
}
