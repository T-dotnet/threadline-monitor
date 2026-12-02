"""Threadline Monitor - reference scorer for Research Pack v1.1.

Implements ONLY the rules documented in scoring/*.json (authoritative rules, plus explicitly
labelled Threadline interim configurations). Used to generate and verify the
independently generated test vectors. Not production code.
"""
import math, json

# ------------------------------------------------------------------ helpers
def round_half_up(x):
    """Interim display/rounding configuration for proration (decision D-SCORE-1). Not an owner rule."""
    return int(math.floor(x + 0.5))

# ------------------------------------------------------------------ SWAN (PhenX 121502)
SWAN_CODE = {'far below': 3, 'below': 2, 'slightly below': 1, 'average': 0, 'slightly above': -1, 'above': -2, 'far above': -3}

def swan(responses, profile='phenx'):
    """responses: dict item_no(1..18) -> label or None.
    profile 'phenx': omitted items dropped; >half omitted => 'probably not valid' flag.
    profile 'threadline_demo': all 18 items required; domain means only."""
    out = {}
    if profile == 'threadline_demo' and any(responses.get(i) is None for i in range(1, 19)):
        return {'status': 'rejected_incomplete', 'reason': 'Threadline demo profile requires all 18 items'}
    for key, items in (('inattention', range(1, 10)), ('hyperactivity_impulsivity', range(10, 19)), ('all_items', range(1, 19))):
        if profile == 'threadline_demo' and key == 'all_items':
            continue
        vals = [SWAN_CODE[responses[i]] for i in items if responses.get(i) is not None]
        n_items = len(list(items)); omitted = n_items - len(vals)
        if not vals:
            out[key] = {'total': None, 'average': None, 'completed': 0, 'omitted': omitted, 'validity': 'not_scorable'}
            continue
        tot = sum(vals)
        out[key] = {'total': tot, 'average': tot / len(vals), 'completed': len(vals), 'omitted': omitted,
                    'validity': 'probably_not_valid' if omitted > n_items / 2 else 'valid'}
    return {'status': 'scored', 'scales': out}

# ------------------------------------------------------------------ RCADS-25 (UCLA manual scoring)
RC_DEP = [1, 4, 8, 10, 13, 15, 16, 19, 21, 24]
RC_ANX = [i for i in range(1, 26) if i not in RC_DEP]
RC_CODE = {'never': 0, 'sometimes': 1, 'often': 2, 'always': 3}

def _prorate(vals, n, max_missing):
    missing = n - len(vals)
    if missing > max_missing:
        return {'raw': None, 'prorated_unrounded': None, 'missing': missing, 'status': 'not_scored'}
    s = sum(vals)
    unr = s / len(vals) * n if missing else float(s)
    return {'raw': round_half_up(unr) if missing else s, 'prorated_unrounded': round(unr, 4), 'missing': missing, 'status': 'scored'}

def rcads25(responses, tables=None, form=None, sex=None, us_grade=None):
    """responses: dict item_no -> label or None."""
    dep = _prorate([RC_CODE[responses[i]] for i in RC_DEP if responses.get(i) is not None], 10, 2)
    anx = _prorate([RC_CODE[responses[i]] for i in RC_ANX if responses.get(i) is not None], 15, 3)
    # Total A+D: interim conservative configuration (D-RCADS-5) - only when all 25 items answered.
    allv = [RC_CODE[responses[i]] for i in range(1, 26) if responses.get(i) is not None]
    tot = {'raw': sum(allv), 'status': 'scored'} if len(allv) == 25 else {'raw': None, 'status': 'not_scored_interim_rule'}
    out = {'total_depression': dep, 'total_anxiety': anx, 'total_anxiety_and_depression': tot}
    if tables and form and sex and us_grade:
        band = grade_band(us_grade)
        for k, tk in (('total_depression', 'totalDepression'), ('total_anxiety', 'totalAnxiety'), ('total_anxiety_and_depression', 'totalAnxietyAndDepression')):
            raw = out[k]['raw']
            out[k]['tScore'] = None if (raw is None or band is None) else tables[form][band][sex][tk][str(raw)]
            out[k]['tScoreStatus'] = 'no_norm_band' if band is None else ('n/a' if raw is None else 'looked_up')
    return out

def grade_band(g):
    for lo, hi, label in ((3, 4, '3rd & 4th'), (5, 6, '5th & 6th'), (7, 8, '7th & 8th'), (9, 10, '9th & 10th'), (11, 12, '11th & 12th')):
        if lo <= g <= hi:
            return label
    return None

def us_grade_from_age(age_years):
    """UCLA scoring downloads page: for users outside the US, 'subtract 6 from the age of the youth'."""
    return int(age_years) - 6

# ------------------------------------------------------------------ SDQ (parent, 4-17)
SDQ_SCALES = {'emotional_problems': [3, 8, 13, 16, 24], 'conduct_problems': [5, 7, 12, 18, 22], 'hyperactivity': [2, 10, 15, 21, 25],
              'peer_problems': [6, 11, 14, 19, 23], 'prosocial': [1, 4, 9, 17, 20]}
SDQ_REV = {7, 11, 14, 21, 25}
SDQ_CODE = {'not_true': 0, 'somewhat_true': 1, 'certainly_true': 2}  # option keys from v1.0 definitions (no SDQ wording)
IMPACT_SCORE = {'not_at_all': 0, 'only_a_little': 0, 'quite_a_lot': 1, 'a_great_deal': 2}

def sdq(responses, impact=None):
    sc = {}
    for k, items in SDQ_SCALES.items():
        vals = []
        for i in items:
            r = responses.get(i)
            if r is None:
                continue
            v = SDQ_CODE[r]
            vals.append(2 - v if i in SDQ_REV else v)
        if len(vals) < 3:
            sc[k] = {'score': None, 'status': 'not_scored', 'completed': len(vals)}
        elif len(vals) == 5:
            sc[k] = {'score': sum(vals), 'status': 'scored', 'completed': 5}
        else:
            unr = sum(vals) / len(vals) * 5
            sc[k] = {'score': round_half_up(unr), 'unrounded': round(unr, 4), 'status': 'scored_prorated', 'completed': len(vals)}
    comp = ['emotional_problems', 'conduct_problems', 'hyperactivity', 'peer_problems']
    td = None if any(sc[c]['score'] is None for c in comp) else sum(sc[c]['score'] for c in comp)
    ext = None if any(sc[c]['score'] is None for c in ('conduct_problems', 'hyperactivity')) else sc['conduct_problems']['score'] + sc['hyperactivity']['score']
    inn = None if any(sc[c]['score'] is None for c in ('emotional_problems', 'peer_problems')) else sc['emotional_problems']['score'] + sc['peer_problems']['score']
    out = {'scales': sc, 'total_difficulties': td, 'externalising': ext, 'internalising': inn}
    if impact is not None:
        if impact.get('overall') == 'no':
            out['impact'] = 0
        else:
            keys = ['distress', 'home_life', 'friendships', 'classroom_learning', 'leisure_activities']
            if any(impact.get(k) is None for k in keys):
                out['impact'] = None  # proration of impact not stated (A-4)
            else:
                out['impact'] = sum(IMPACT_SCORE[impact[k]] for k in keys)
    return out

# ------------------------------------------------------------------ WFIRS-P
WF_DOMAINS = {'family': 10, 'school_learning': 4, 'school_behaviour': 6, 'life_skills': 10, 'self_concept': 3, 'social_activities': 7, 'risky_activities': 10}

def wfirsp(responses):
    """responses: dict (domain, n) -> 0..3 | 'na' | None (blank)."""
    out = {}; allv = []
    for d, n in WF_DOMAINS.items():
        vals = [responses.get((d, i)) for i in range(1, n + 1)]
        scored = [v for v in vals if isinstance(v, int)]
        allv += scored
        out[d] = {'count_2_or_3': sum(1 for v in scored if v >= 2), 'total': sum(scored) if scored else None,
                  'mean': (sum(scored) / len(scored)) if scored else None, 'n_scored': len(scored),
                  'n_na': sum(1 for v in vals if v == 'na'), 'n_blank': sum(1 for v in vals if v is None),
                  'owner_impairment_rule_met': (sum(1 for v in scored if v == 2) >= 2 or any(v == 3 for v in scored)
                                               or ((sum(scored) / len(scored)) > 1.5 if scored else False))}
    sch = [responses.get((d, i)) for d in ('school_learning', 'school_behaviour') for i in range(1, WF_DOMAINS[d] + 1)]
    schs = [v for v in sch if isinstance(v, int)]
    out['school_combined'] = {'count_2_or_3': sum(1 for v in schs if v >= 2), 'total': sum(schs) if schs else None, 'mean': (sum(schs) / len(schs)) if schs else None, 'n_scored': len(schs)}
    out['overall'] = {'count_2_or_3': sum(1 for v in allv if v >= 2), 'total': sum(allv), 'mean': sum(allv) / len(allv) if allv else None, 'n_scored': len(allv)}
    return out

# ------------------------------------------------------------------ LMS (growth references)
def lms_z(x, L, M, S):
    if x <= 0:
        raise ValueError('measurement must be positive')
    if L == 0:
        return math.log(x / M) / S
    return ((x / M) ** L - 1) / (L * S)

def lms_x(z, L, M, S):
    if L == 0:
        return M * math.exp(S * z)
    return M * (1 + L * S * z) ** (1 / L)

def z_to_percentile(z):
    return 50 * (1 + math.erf(z / math.sqrt(2)))

def bmi(weight_kg, height_cm):
    return weight_kg / ((height_cm / 100) ** 2)
