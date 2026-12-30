#![no_std]

use soroban_sdk::{contract, contractimpl, contracterror, contractevent, contracttype, token, Address, Env, Vec};

#[contracterror]
#[derive(Copy, Clone, Debug, Eq, PartialEq, PartialOrd, Ord)]
#[repr(u32)]
pub enum AgentError {
    AlreadyInitialized = 1,
    NotInitialized = 2,
    MerchantNotAllowed = 3,
    DailyLimitExceeded = 4,
    InvalidAmount = 5,
    Unauthorized = 6,
    ContractPaused = 7,
}

#[contractevent]
pub struct InitEvent {
    pub owner: Address,
    pub agent: Address,
    pub token: Address,
    pub daily_limit: i128,
}

#[contractevent]
pub struct MerchantUpdatedEvent {
    pub merchant: Address,
    pub allowed: bool,
}

#[contractevent]
pub struct PaidEvent {
    pub merchant: Address,
    pub amount: i128,
    pub timestamp: u64,
}

#[contractevent]
pub struct LimitExceededEvent {
    pub merchant: Address,
    pub attempted_amount: i128,
    pub current_spent: i128,
    pub daily_limit: i128,
}

#[contractevent]
pub struct DailyLimitUpdatedEvent {
    pub new_limit: i128,
}

#[contractevent]
pub struct AgentUpdatedEvent {
    pub new_agent: Address,
}

#[contractevent]
pub struct ContractPausedEvent {
    pub paused: bool,
}

#[contracttype]
pub enum DataKey {
    Owner,
    Agent,
    Token,
    DailyLimit,
    SpentToday,
    LastResetDay,
    AllowedMerchant(Address),
    Paused,
}

#[contract]
pub struct AgentGuardContract;

#[contractimpl]
impl AgentGuardContract {
    /// Initialize the policy-enforced wallet.
    pub fn init(
        env: Env,
        owner: Address,
        agent: Address,
        token: Address,
        daily_limit: i128,
    ) -> Result<(), AgentError> {
        if env.storage().instance().has(&DataKey::Owner) {
            return Err(AgentError::AlreadyInitialized);
        }

        owner.require_auth();

        if daily_limit <= 0 {
            return Err(AgentError::InvalidAmount);
        }

        let current_day = env.ledger().timestamp() / 86_400;

        env.storage().instance().set(&DataKey::Owner, &owner);
        env.storage().instance().set(&DataKey::Agent, &agent);
        env.storage().instance().set(&DataKey::Token, &token);
        env.storage().instance().set(&DataKey::DailyLimit, &daily_limit);
        env.storage().instance().set(&DataKey::SpentToday, &0i128);
        env.storage().instance().set(&DataKey::LastResetDay, &current_day);
        env.storage().instance().set(&DataKey::Paused, &false);

        env.events().publish(
            ("ag", "init"),
            InitEvent {
                owner: owner.clone(),
                agent: agent.clone(),
                token: token.clone(),
                daily_limit,
            },
        );

        Ok(())
    }

    /// Owner adds or removes an approved merchant address.
    pub fn set_merchant(
        env: Env,
        merchant: Address,
        allowed: bool,
    ) -> Result<(), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        owner.require_auth();

        env.storage()
            .persistent()
            .set(&DataKey::AllowedMerchant(merchant.clone()), &allowed);

        env.events().publish(
            ("ag", "merchant_updated"),
            MerchantUpdatedEvent { merchant, allowed },
        );

        Ok(())
    }

    /// Owner updates the daily spending limit.
    pub fn update_daily_limit(env: Env, new_limit: i128) -> Result<(), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        owner.require_auth();

        if new_limit <= 0 {
            return Err(AgentError::InvalidAmount);
        }

        env.storage()
            .instance()
            .set(&DataKey::DailyLimit, &new_limit);

        env.events().publish(
            ("ag", "limit_updated"),
            DailyLimitUpdatedEvent { new_limit },
        );

        Ok(())
    }

    /// Owner updates the authorized agent address.
    pub fn update_agent(env: Env, new_agent: Address) -> Result<(), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        owner.require_auth();

        env.storage().instance().set(&DataKey::Agent, &new_agent);

        env.events().publish(
            ("ag", "agent_updated"),
            AgentUpdatedEvent {
                new_agent,
            },
        );

        Ok(())
    }

    /// Owner pause/unpause the contract (emergency measure).
    pub fn set_paused(env: Env, paused: bool) -> Result<(), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        owner.require_auth();

        env.storage().instance().set(&DataKey::Paused, &paused);

        env.events().publish(
            ("ag", "paused"),
            ContractPausedEvent { paused },
        );

        Ok(())
    }

    /// Owner withdraws remaining funds (emergency drain).
    pub fn withdraw(env: Env, amount: i128) -> Result<(), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        owner.require_auth();

        if amount <= 0 {
            return Err(AgentError::InvalidAmount);
        }

        let token_addr: Address = env
            .storage()
            .instance()
            .get(&DataKey::Token)
            .ok_or(AgentError::NotInitialized)?;

        let token_client = token::Client::new(&env, &token_addr);
        token_client.transfer(&env.current_contract_address(), &owner, &amount);

        Ok(())
    }

    /// Agent executes a payment only if merchant is whitelisted and within daily limit.
    pub fn pay(env: Env, merchant: Address, amount: i128) -> Result<(), AgentError> {
        if amount <= 0 {
            return Err(AgentError::InvalidAmount);
        }

        let paused: bool = env
            .storage()
            .instance()
            .get(&DataKey::Paused)
            .unwrap_or(false);

        if paused {
            return Err(AgentError::ContractPaused);
        }

        let agent: Address = env
            .storage()
            .instance()
            .get(&DataKey::Agent)
            .ok_or(AgentError::NotInitialized)?;

        agent.require_auth();

        let is_allowed: bool = env
            .storage()
            .persistent()
            .get(&DataKey::AllowedMerchant(merchant.clone()))
            .unwrap_or(false);

        if !is_allowed {
            return Err(AgentError::MerchantNotAllowed);
        }

        let current_day = env.ledger().timestamp() / 86_400;
        let last_day: u64 = env
            .storage()
            .instance()
            .get(&DataKey::LastResetDay)
            .unwrap_or(0);

        let mut spent: i128 = if current_day > last_day {
            env.storage()
                .instance()
                .set(&DataKey::LastResetDay, &current_day);
            0
        } else {
            env.storage()
                .instance()
                .get(&DataKey::SpentToday)
                .unwrap_or(0)
        };

        let daily_limit: i128 = env
            .storage()
            .instance()
            .get(&DataKey::DailyLimit)
            .unwrap_or(0);

        if spent + amount > daily_limit {
            env.events().publish(
                ("ag", "limit_exceeded"),
                LimitExceededEvent {
                    merchant,
                    attempted_amount: amount,
                    current_spent: spent,
                    daily_limit,
                },
            );
            return Err(AgentError::DailyLimitExceeded);
        }

        spent += amount;
        env.storage()
            .instance()
            .set(&DataKey::SpentToday, &spent);

        let token_addr: Address = env
            .storage()
            .instance()
            .get(&DataKey::Token)
            .ok_or(AgentError::NotInitialized)?;

        let token_client = token::Client::new(&env, &token_addr);
        token_client.transfer(&env.current_contract_address(), &merchant, &amount);

        env.events().publish(
            ("ag", "paid"),
            PaidEvent {
                merchant,
                amount,
                timestamp: env.ledger().timestamp(),
            },
        );

        Ok(())
    }

    /// Query remaining daily allowance.
    pub fn remaining_allowance(env: Env) -> Result<i128, AgentError> {
        let current_day = env.ledger().timestamp() / 86_400;
        let last_day: u64 = env
            .storage()
            .instance()
            .get(&DataKey::LastResetDay)
            .unwrap_or(0);

        let spent: i128 = if current_day > last_day {
            0
        } else {
            env.storage()
                .instance()
                .get(&DataKey::SpentToday)
                .unwrap_or(0)
        };

        let daily_limit: i128 = env
            .storage()
            .instance()
            .get(&DataKey::DailyLimit)
            .ok_or(AgentError::NotInitialized)?;

        Ok(daily_limit - spent)
    }

    /// Query if a merchant is whitelisted.
    pub fn is_merchant_allowed(env: Env, merchant: Address) -> Result<bool, AgentError> {
        env.storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        let is_allowed: bool = env
            .storage()
            .persistent()
            .get(&DataKey::AllowedMerchant(merchant))
            .unwrap_or(false);

        Ok(is_allowed)
    }

    /// Query contract status.
    pub fn get_status(env: Env) -> Result<(Address, Address, Address, i128, i128, bool), AgentError> {
        let owner: Address = env
            .storage()
            .instance()
            .get(&DataKey::Owner)
            .ok_or(AgentError::NotInitialized)?;

        let agent: Address = env
            .storage()
            .instance()
            .get(&DataKey::Agent)
            .ok_or(AgentError::NotInitialized)?;

        let token: Address = env
            .storage()
            .instance()
            .get(&DataKey::Token)
            .ok_or(AgentError::NotInitialized)?;

        let daily_limit: i128 = env
            .storage()
            .instance()
            .get(&DataKey::DailyLimit)
            .unwrap_or(0);

        let spent: i128 = env
            .storage()
            .instance()
            .get(&DataKey::SpentToday)
            .unwrap_or(0);

        let paused: bool = env
            .storage()
            .instance()
            .get(&DataKey::Paused)
            .unwrap_or(false);

        Ok((owner, agent, token, daily_limit, spent, paused))
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use soroban_sdk::{testutils::*, Env};

    fn create_contract(env: &Env) -> Address {
        env.register_contract(None, AgentGuardContract)
    }

    fn setup(env: &Env) -> (Address, Address, Address, Address) {
        let owner = Address::generate(env);
        let agent = Address::generate(env);
        let token = Address::generate(env);
        let contract = create_contract(env);

        (contract, owner, agent, token)
    }

    #[test]
    fn test_init_success() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);

        env.mock_all_auths();

        let result = AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        );

        assert!(result.is_ok());
    }

    #[test]
    fn test_init_already_initialized() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        )
        .unwrap();

        let result = AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            2_000_000_000,
        );

        assert_eq!(result, Err(AgentError::AlreadyInitialized));
    }

    #[test]
    fn test_init_invalid_limit() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);

        env.mock_all_auths();

        let result = AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            0,
        );

        assert_eq!(result, Err(AgentError::InvalidAmount));
    }

    #[test]
    fn test_set_merchant_success() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        )
        .unwrap();

        let result = AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true);
        assert!(result.is_ok());

        let is_allowed = AgentGuardContract::is_merchant_allowed(env.clone(), merchant.clone())
            .unwrap();
        assert!(is_allowed);
    }

    #[test]
    fn test_set_merchant_not_initialized() {
        let env = Env::default();
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        let result = AgentGuardContract::set_merchant(env.clone(), merchant, true);
        assert_eq!(result, Err(AgentError::NotInitialized));
    }

    #[test]
    fn test_payment_success() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), 100_000_000);
        assert!(result.is_ok());
    }

    #[test]
    fn test_payment_merchant_not_allowed() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        )
        .unwrap();

        // Don't whitelist merchant
        let result = AgentGuardContract::pay(env.clone(), merchant, 100_000_000);
        assert_eq!(result, Err(AgentError::MerchantNotAllowed));
    }

    #[test]
    fn test_payment_exceeds_daily_limit() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        let daily_limit = 100_000_000;
        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            daily_limit,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        // Try to pay more than daily limit
        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), daily_limit + 1);
        assert_eq!(result, Err(AgentError::DailyLimitExceeded));
    }

    #[test]
    fn test_payment_invalid_amount() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            1_000_000_000,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), 0);
        assert_eq!(result, Err(AgentError::InvalidAmount));

        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), -100);
        assert_eq!(result, Err(AgentError::InvalidAmount));
    }

    #[test]
    fn test_daily_limit_reset() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            100_000_000,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        // First payment
        AgentGuardContract::pay(env.clone(), merchant.clone(), 50_000_000).unwrap();

        // Advance time by 1 day
        let advance_time = 86_400u64;
        env.ledger().with_mut(|l| l.timestamp = l.timestamp + advance_time);

        // Second payment on new day should work (allowance reset)
        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), 50_000_000);
        assert!(result.is_ok());
    }

    #[test]
    fn test_remaining_allowance() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        let daily_limit = 100_000_000;
        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            daily_limit,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        let allowance = AgentGuardContract::remaining_allowance(env.clone()).unwrap();
        assert_eq!(allowance, daily_limit);

        AgentGuardContract::pay(env.clone(), merchant.clone(), 30_000_000).unwrap();

        let allowance = AgentGuardContract::remaining_allowance(env.clone()).unwrap();
        assert_eq!(allowance, 70_000_000);
    }

    #[test]
    fn test_update_daily_limit() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            100_000_000,
        )
        .unwrap();

        let result = AgentGuardContract::update_daily_limit(env.clone(), 200_000_000);
        assert!(result.is_ok());

        let (_, _, _, new_limit, _, _) = AgentGuardContract::get_status(env.clone()).unwrap();
        assert_eq!(new_limit, 200_000_000);
    }

    #[test]
    fn test_pause_contract() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            100_000_000,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        // Pause contract
        AgentGuardContract::set_paused(env.clone(), true).unwrap();

        // Payment should fail
        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), 50_000_000);
        assert_eq!(result, Err(AgentError::ContractPaused));
    }

    #[test]
    fn test_exact_boundary_spend() {
        let env = Env::default();
        let (contract, owner, agent, token) = setup(&env);
        let merchant = Address::generate(&env);

        env.mock_all_auths();

        let daily_limit = 100_000_000;
        AgentGuardContract::init(
            env.clone(),
            owner.clone(),
            agent.clone(),
            token.clone(),
            daily_limit,
        )
        .unwrap();

        AgentGuardContract::set_merchant(env.clone(), merchant.clone(), true).unwrap();

        // Spend exactly the limit
        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), daily_limit);
        assert!(result.is_ok());

        // Try to spend 1 more
        let result = AgentGuardContract::pay(env.clone(), merchant.clone(), 1);
        assert_eq!(result, Err(AgentError::DailyLimitExceeded));
    }
}
