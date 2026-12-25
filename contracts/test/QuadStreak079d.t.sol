// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {QuadStreak079d} from "../QuadStreak079d.sol";

contract QuadStreak079dTest is Test, PaymentObserver {
    CallbackDollar private gd;
    QuadStreak079d private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new QuadStreak079d(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        
    }

    function testExploitUnauthorizedCall() public {
        app.begin("Read", 70 ether);
        expectRevert(guest, address(app), abi.encodeCall(app.finish, ()), "a stranger has no run");
        expectRevert(guest, address(app), abi.encodeCall(app.tick, ("Done")), "a stranger can't tick");
        try app.finish() { assertTrue(false, "no early exit"); } catch {}
        assertEq(app.held(), 70 ether, "the stake stays put");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.begin("Read", 70 ether);
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(app.held(), 70 ether, "one stake");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.begin("Read", 70 ether) {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.publisher(), address(this), "the wallet passed in is the publisher");
    }

    
}
