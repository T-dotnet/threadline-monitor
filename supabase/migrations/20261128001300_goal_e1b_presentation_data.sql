-- Historical migration marker for the isolated Goal E1B presentation dataset.
-- The hosted database received the synthetic dataset through the original generated migration.
-- New environments must use scripts/load-expert-presentation-data.mjs so account identities are resolved locally and curated records remain untouched.
select true;
