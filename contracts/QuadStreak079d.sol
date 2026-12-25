// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodBuildContext} from "./goodbuild/GoodBuildContext.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

error AlreadySetUp();
error NotForThisWallet();
error CheckTheDetails();
error NotOpenRightNow();
error AlreadyDone();
error NothingToCollect();

abstract contract StudioApp is ReentrancyGuard, GoodBuildContext {
    using SafeERC20 for IERC20;

    IERC20 public immutable gd;
    /// The person this app belongs to: their own wallet, passed in, because GoodBuild's daily contract deploys it.
    address public publisher;
    /// G$ this app holds for people. Never more than its balance.
    uint256 public held;

    event MoneyIn(address indexed from, uint256 amount);
    event MoneyOut(address indexed to, uint256 amount);

    constructor(IERC20 gd_, address publisher_) {
        gd = gd_;
        if (publisher_ != address(0)) _start(publisher_);
    }

    /// Runs only while a pointer to the master is being created: a contract has no code until its creation ends.
    function setUp(address publisher_) external {
        if (address(this).code.length != 0 || publisher_ == address(0)) revert AlreadySetUp();
        _start(publisher_);
    }

    function _start(address publisher_) private {
        publisher = publisher_;
        _begin();
    }

    function _begin() internal virtual {}

    modifier onlyPublisher() {
        if (_msgSender() != publisher) revert NotForThisWallet();
        _;
    }

    function _take(uint256 amount) internal {
        if (amount == 0) revert CheckTheDetails();
        held += amount;
        emit MoneyIn(_msgSender(), amount);
        gd.safeTransferFrom(_msgSender(), address(this), amount);
    }

    function _give(address to, uint256 amount) internal {
        if (amount == 0) return;
        held -= amount;
        emit MoneyOut(to, amount);
        gd.safeTransfer(to, amount);
    }

    function _words(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 96) revert CheckTheDetails();
    }

    /// Longer writing: a page, a pitch, a message.
    function _long(string calldata text) internal pure {
        if (bytes(text).length == 0 || bytes(text).length > 280) revert CheckTheDetails();
    }

    /// Which records a page holds, newest first: the place after its newest one, and how many it has.
    function _page(uint256 count, uint256 back, uint256 size) internal pure returns (uint256 top, uint256 shown) {
        top = back > count / size ? 0 : count - back * size;
        shown = _min(top, size);
    }

    function _pages(uint256 count, uint256 size) internal pure returns (uint256) { return count == 0 ? 1 : (count + size - 1) / size; }

    function _min(uint256 a, uint256 b) internal pure returns (uint256) {
        return a < b ? a : b;
    }
}

contract QuadStreak079d is StudioApp {
    constructor(IERC20 gd_, address publisher_) StudioApp(gd_, publisher_) {}

    struct Run { uint256 id; address who; string goal; uint256 stake; uint256 first; uint256 done; uint256 count; uint256 cheers; string note; bool closed; }
    struct Look { uint256 time; uint256 pages; uint256 bonus; uint256 perfect; uint256 today; uint256 mine; Run my; Run[] runs; }

    uint256 public bonus;
    uint256 public perfect;
    Run[] private runs;
    mapping(address => uint256) public runOf;
    mapping(uint256 => mapping(address => uint256)) private lastCheer;

    function begin(string calldata goal, uint256 stake) external nonReentrant {
        if (runOf[_msgSender()] != 0) revert AlreadyDone();
        if (stake < 7 ether) revert CheckTheDetails();
        _words(goal);
        Run storage run = runs.push();
        (run.id, run.who, run.goal) = (runs.length, _msgSender(), goal);
        (run.stake, run.first) = (stake, block.timestamp / 1 days);
        runOf[_msgSender()] = run.id;
        _take(stake);
    }

    /// done has one bit for each day, so a day can only be ticked once and only on that day.
    function tick(string calldata note) external {
        if (runOf[_msgSender()] == 0) revert NotForThisWallet();
        Run storage run = runs[runOf[_msgSender()] - 1];
        uint256 at = block.timestamp / 1 days - run.first;
        if (at > 6) revert NotOpenRightNow();
        if (run.done >> at & 1 == 1) revert AlreadyDone();
        _words(note);
        run.done |= 1 << at;
        ++run.count;
        run.note = note;
    }

    function finish() external nonReentrant {
        if (runOf[_msgSender()] == 0) revert NotForThisWallet();
        Run storage run = runs[runOf[_msgSender()] - 1];
        if (run.count != 7 && block.timestamp / 1 days < run.first + 7) revert NotOpenRightNow();
        runOf[_msgSender()] = 0;
        run.closed = true;
        uint256 out = run.stake;
        if (run.count == 7) {
            uint256 extra = _min(bonus / 10, run.stake / 5);
            bonus -= extra;
            ++perfect;
            out += extra;
        } else {
            out = run.stake * run.count / 7;
            bonus += run.stake - out;
        }
        _give(_msgSender(), out);
    }

    function cheer(uint256 id) external {
        uint256 today = block.timestamp / 1 days;
        if (id == 0 || id > runs.length || runs[id - 1].closed || runs[id - 1].who == _msgSender()) revert CheckTheDetails();
        if (lastCheer[id][_msgSender()] == today) revert AlreadyDone();
        lastCheer[id][_msgSender()] = today;
        ++runs[id - 1].cheers;
    }

    function look(address user, uint256 back) external view returns (Look memory v) {
        (uint256 top, uint256 size) = _page(runs.length, back, 12);
        v = Look(block.timestamp, _pages(runs.length, 12), bonus, perfect, block.timestamp / 1 days, runOf[user], runOf[user] == 0 ? v.my : runs[runOf[user] - 1], new Run[](size));
        for (uint256 i; i < size; ++i) v.runs[i] = runs[top - 1 - i];
    }
}
