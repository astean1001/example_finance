# Fundraising Protocol

온체인 모금(펀드레이징) 프로토콜의 예제 구현입니다. 캠페인/볼트/트레저리/오라클/라우터를 통해 자산 예치, 보상, 집행을 다룹니다.

## 디렉터리 구조
- `contracts/tokens/`
  - `SimpleERC20.sol`, `ProtocolToken.sol`, `RewardToken.sol`(ERC777), `TestAsset.sol`
- `contracts/oracle/`
  - `OracleAdapter.sol` (UniswapV2 USDT-asset 페어 기반 가격 산출, USDT 1e6 단위)
- `contracts/treasury/`
  - `Treasury.sol`
- `contracts/router/`
  - `Router.sol`
- `contracts/interfaces/`
  - `IERC20.sol`, `IVault.sol`, `IFundraisingManager.sol`, `IUniswapV2Pair.sol`
- `contracts/vaults/`
  - `VaultBase.sol`, `BasicVault.sol`, `FeeVault.sol`, `EtherVault.sol`, `UpgradableVault.sol`
- `contracts/manager/`
  - `FundraisingManager.sol`
- `contracts/factory/`
  - `VaultFactory.sol`
- `contracts/system/`
  - `SystemDeployer.sol`

## 주요 컴포넌트 역할
- `OracleAdapter`
  - UniswapV2 `USDT-asset` 페어의 리저브로 가격을 계산합니다. `consult(asset, amount)`는 USDT 단위(1e6)로 환산값을 반환합니다.
- `VaultBase` 및 파생 볼트들
  - ERC20 자산 예치/인출, `totalShares` 비례 보상 분배를 관리합니다.
  - `FundraisingManager`를 통해 USD(USDT) 기준 검증을 수행할 수 있습니다.
  - `BasicVault`: 기본 예치/주식 로직
  - `FeeVault`: 예치 시 수수료 분리 및 수취자 전송
  - `EtherVault`: ETH 전용 볼트(입출금 ETH)
  - `UpgradableVault`: 단순 서명 검증 기반 업그레이드 데모
- `FundraisingManager`
  - 캠페인 레지스트리, 캡(soft/hard) 검증, 가격 조회(`consultValue`) 제공
  - `preDepositCheck`에서 USD 기준 한도 검증 수행
- `Treasury`
  - 기부 수령(`donate`) 및 지출(`pay`) 관리
- `Router`
  - 제한된 동적 호출 실행(특정 키워드 차단)
- `VaultFactory`
  - 다양한 볼트 생성 및 이벤트 방출
- `SystemDeployer`
  - 로컬 개발용 배포 헬퍼. USDT/WETH 테스트 토큰 및 코어 컴포넌트 배포, 오라클 페어 등록 `seedOracle(asset, pair)` 지원

## 사용
```bash
npm install
npm run compile
```

테스트/배포는 필요에 따라 `scripts/` 및 `test/`에 추가하세요.
